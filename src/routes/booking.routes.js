const express = require('express');
const router = express.Router();
const pool = require('../config/db');

// 1A. Đặt chỗ hoặc vào danh sách chờ (chống overbooking bằng Transaction + FOR UPDATE)
router.post('/', async (req, res) => {
  const { buoi_hoc_id, hoi_vien_id } = req.body;

  if (!buoi_hoc_id || !hoi_vien_id) {
    return res.status(400).json({ message: 'Thiếu buoi_hoc_id hoặc hoi_vien_id' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    // Khóa bản ghi phòng tập của buổi học để chống 2 người đặt cùng lúc vượt sức chứa
    const roomRes = await client.query(
      `SELECT pt.id, pt.suc_chua, bh.trang_thai AS trang_thai_buoi
       FROM buoi_hoc bh
       JOIN lop_hoc lh ON bh.lop_hoc_id = lh.id
       JOIN phong_tap pt ON lh.phong_tap_id = pt.id
       WHERE bh.id = $1
       FOR UPDATE`,
      [buoi_hoc_id]
    );

    if (roomRes.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ message: 'Buổi học không tồn tại' });
    }

    const { suc_chua, trang_thai_buoi } = roomRes.rows[0];
    if (trang_thai_buoi === 'HUY' || trang_thai_buoi === 'DA_KET_THUC') {
      await client.query('ROLLBACK');
      return res.status(400).json({ message: 'Buổi học không mở đặt chỗ' });
    }

    // Kiểm tra hội viên đã có phiếu DA_DAT hoặc CHO ở buổi này chưa
    const existingRes = await client.query(
      `SELECT id, trang_thai
       FROM dat_cho
       WHERE buoi_hoc_id = $1 AND hoi_vien_id = $2 AND trang_thai IN ('DA_DAT', 'CHO')`,
      [buoi_hoc_id, hoi_vien_id]
    );

    if (existingRes.rowCount > 0) {
      await client.query('ROLLBACK');
      return res.status(409).json({
        message: 'Hội viên đã đặt chỗ hoặc đang nằm trong danh sách chờ của buổi học này',
        booking: existingRes.rows[0],
      });
    }

    // Kiểm tra gói tập còn hiệu lực (còn hạn ngày và còn số buổi nếu có giới hạn)
    const pkgRes = await client.query(
      `SELECT id, ket_thuc, so_buoi_con
       FROM dang_ky_goi
       WHERE hoi_vien_id = $1
         AND trang_thai = 'HIEU_LUC'
         AND (ket_thuc IS NULL OR ket_thuc >= CURRENT_DATE)
         AND (so_buoi_con IS NULL OR so_buoi_con > 0)
       ORDER BY ket_thuc ASC NULLS LAST
       LIMIT 1`,
      [hoi_vien_id]
    );

    if (pkgRes.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(403).json({
        message: 'Hội viên không có gói tập còn hiệu lực hoặc đã hết buổi',
      });
    }

    // Đếm số suất đã đặt chính thức hiện tại
    const countRes = await client.query(
      `SELECT COUNT(*)::int AS da_dat
       FROM dat_cho
       WHERE buoi_hoc_id = $1 AND trang_thai = 'DA_DAT'`,
      [buoi_hoc_id]
    );

    const daDat = countRes.rows[0].da_dat;
    const trangThaiMoi = daDat < suc_chua ? 'DA_DAT' : 'CHO';

    const insertRes = await client.query(
      `INSERT INTO dat_cho (buoi_hoc_id, hoi_vien_id, trang_thai, dat_luc)
       VALUES ($1, $2, $3, NOW())
       RETURNING *`,
      [buoi_hoc_id, hoi_vien_id, trangThaiMoi]
    );

    await client.query('COMMIT');

    return res.status(201).json({
      message:
        trangThaiMoi === 'DA_DAT'
          ? 'Đặt chỗ thành công'
          : 'Lớp đã đầy, hội viên đã được đưa vào danh sách chờ',
      data: insertRes.rows[0],
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Booking error:', err);
    return res.status(500).json({ message: 'Lỗi máy chủ khi xử lý đặt chỗ' });
  } finally {
    client.release();
  }
});

// 1B. Hủy đặt chỗ và tự động đôn người đầu danh sách chờ lên DA_DAT
router.patch('/:id/cancel', async (req, res) => {
  const { id } = req.params;

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    const bookingRes = await client.query(
      `SELECT * FROM dat_cho WHERE id = $1 FOR UPDATE`,
      [id]
    );

    if (bookingRes.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ message: 'Không tìm thấy phiếu đặt chỗ' });
    }

    const current = bookingRes.rows[0];
    if (current.trang_thai === 'HUY') {
      await client.query('ROLLBACK');
      return res.status(400).json({ message: 'Phiếu đặt chỗ này đã được hủy trước đó' });
    }

    const prevStatus = current.trang_thai;

    const updatedRes = await client.query(
      `UPDATE dat_cho
       SET trang_thai = 'HUY'
       WHERE id = $1
       RETURNING *`,
      [id]
    );

    let promoted = null;
    if (prevStatus === 'DA_DAT') {
      const nextWaitlistRes = await client.query(
        `SELECT id
         FROM dat_cho
         WHERE buoi_hoc_id = $1 AND trang_thai = 'CHO'
         ORDER BY dat_luc ASC, id ASC
         LIMIT 1
         FOR UPDATE`,
        [current.buoi_hoc_id]
      );

      if (nextWaitlistRes.rowCount > 0) {
        const promoRes = await client.query(
          `UPDATE dat_cho
           SET trang_thai = 'DA_DAT'
           WHERE id = $1
           RETURNING *`,
          [nextWaitlistRes.rows[0].id]
        );
        promoted = promoRes.rows[0];
      }
    }

    await client.query('COMMIT');

    return res.status(200).json({
      message: promoted
        ? 'Hủy chỗ thành công và đã tự động đôn hội viên tiếp theo từ danh sách chờ'
        : 'Hủy chỗ thành công',
      cancelled: updatedRes.rows[0],
      promoted_from_waitlist: promoted,
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Cancel booking error:', err);
    return res.status(500).json({ message: 'Lỗi máy chủ khi hủy đặt chỗ' });
  } finally {
    client.release();
  }
});

module.exports = router;
