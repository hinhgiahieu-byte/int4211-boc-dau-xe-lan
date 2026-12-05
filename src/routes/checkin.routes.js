const express = require('express');
const router = express.Router();
const pool = require('../config/db');

// 2. Quét mã QR check-in & kiểm tra hiệu lực gói tập
router.post('/qr', async (req, res) => {
  const { ma_qr, co_so_id, buoi_hoc_id } = req.body;

  if (!ma_qr) {
    return res.status(400).json({ message: 'Thiếu mã QR (ma_qr)' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    const memberRes = await client.query(
      `SELECT hv.id AS hoi_vien_id, hv.ma_qr, nd.ho_ten, nd.trang_thai AS trang_thai_tai_khoan
       FROM hoi_vien hv
       JOIN nguoi_dung nd ON hv.nguoi_dung_id = nd.id
       WHERE hv.ma_qr = $1`,
      [ma_qr]
    );

    if (memberRes.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ message: 'Mã QR không hợp lệ hoặc không tìm thấy hội viên' });
    }

    const member = memberRes.rows[0];
    if (member.trang_thai_tai_khoan !== 'HOAT_DONG') {
      await client.query('ROLLBACK');
      return res.status(403).json({
        message: 'Từ chối check-in: Tài khoản hội viên đang bị khóa hoặc không hoạt động',
        member,
      });
    }

    // Tìm gói tập đang hoạt động của hội viên
    const pkgRes = await client.query(
      `SELECT dkg.*, gt.ten AS ten_goi
       FROM dang_ky_goi dkg
       JOIN goi_tap gt ON dkg.goi_tap_id = gt.id
       WHERE dkg.hoi_vien_id = $1 AND dkg.trang_thai = 'DANG_HOAT_DONG'
       ORDER BY dkg.ket_thuc ASC NULLS LAST, dkg.id DESC
       LIMIT 1
       FOR UPDATE OF dkg`,
      [member.hoi_vien_id]
    );

    if (pkgRes.rowCount === 0) {
      await client.query('ROLLBACK');
      return res.status(403).json({
        message: 'Từ chối check-in: Hội viên chưa có gói tập hoặc gói tập không còn hiệu lực',
        member,
      });
    }

    const pkg = pkgRes.rows[0];
    const isExpired = pkg.ket_thuc && new Date(pkg.ket_thuc) < new Date(new Date().toDateString());
    const outOfSessions = pkg.so_buoi_con !== null && pkg.so_buoi_con <= 0;

    if (isExpired || outOfSessions) {
      await client.query('ROLLBACK');
      return res.status(403).json({
        message: isExpired
          ? 'Từ chối check-in: Gói tập đã hết hạn'
          : 'Từ chối check-in: Gói tập đã hết số buổi',
        member,
        package: {
          id: pkg.id,
          ten_goi: pkg.ten_goi,
          ket_thuc: pkg.ket_thuc,
          so_buoi_con: pkg.so_buoi_con,
        },
      });
    }

    // Trừ 1 buổi nếu gói tập có giới hạn số buổi (và tự chuyển HET_BUOI nếu về 0)
    let updatedPkg = pkg;
    if (pkg.so_buoi_con !== null) {
      const nextSessions = pkg.so_buoi_con - 1;
      const nextStatus = nextSessions === 0 ? 'HET_BUOI' : pkg.trang_thai;
      const decRes = await client.query(
        `UPDATE dang_ky_goi
         SET so_buoi_con = $1, trang_thai = $2
         WHERE id = $3
         RETURNING *`,
        [nextSessions, nextStatus, pkg.id]
      );
      updatedPkg = { ...decRes.rows[0], ten_goi: pkg.ten_goi };
    }

    const resolvedBranchId = co_so_id || 1;
    const checkInRes = await client.query(
      `INSERT INTO check_in (hoi_vien_id, co_so_id, buoi_hoc_id, thoi_diem)
       VALUES ($1, $2, $3, NOW())
       RETURNING *`,
      [member.hoi_vien_id, resolvedBranchId, buoi_hoc_id || null]
    );

    await client.query('COMMIT');

    return res.status(200).json({
      message: 'Check-in thành công',
      member,
      check_in: checkInRes.rows[0],
      package: {
        id: updatedPkg.id,
        ten_goi: updatedPkg.ten_goi,
        ket_thuc: updatedPkg.ket_thuc,
        so_buoi_con: updatedPkg.so_buoi_con,
      },
    });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error('QR check-in error:', err);
    return res.status(500).json({ message: 'Lỗi máy chủ khi xử lý check-in QR' });
  } finally {
    client.release();
  }
});

module.exports = router;
