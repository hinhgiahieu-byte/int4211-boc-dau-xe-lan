const express = require('express');
const router = express.Router();
const pool = require('../config/db');

// 3. Cảnh báo chăm sóc hội viên tự động:
// - Không check-in quá 14 ngày
// - Gói tập sắp hết hạn trong vòng 7 ngày tới
router.get('/members', async (req, res) => {
  try {
    const inactiveRes = await pool.query(`
      SELECT
        hv.id AS hoi_vien_id,
        nd.ho_ten,
        nd.sdt,
        nd.email,
        MAX(ci.thoi_diem) AS lan_checkin_cuoi,
        EXTRACT(DAY FROM (NOW() - MAX(ci.thoi_diem)))::int AS so_ngay_chua_tap
      FROM hoi_vien hv
      JOIN nguoi_dung nd ON hv.nguoi_dung_id = nd.id
      LEFT JOIN check_in ci ON hv.id = ci.hoi_vien_id AND ci.trang_thai = 'THANH_CONG'
      GROUP BY hv.id, nd.ho_ten, nd.sdt, nd.email
      HAVING MAX(ci.thoi_diem) IS NULL OR MAX(ci.thoi_diem) < NOW() - INTERVAL '14 days'
      ORDER BY lan_checkin_cuoi ASC NULLS FIRST
    `);

    const expiringRes = await pool.query(`
      SELECT
        hv.id AS hoi_vien_id,
        nd.ho_ten,
        nd.sdt,
        nd.email,
        gt.ten AS ten_goi,
        dkg.ket_thuc,
        dkg.so_buoi_con,
        (dkg.ket_thuc - CURRENT_DATE)::int AS so_ngay_con_lai
      FROM dang_ky_goi dkg
      JOIN hoi_vien hv ON dkg.hoi_vien_id = hv.id
      JOIN nguoi_dung nd ON hv.nguoi_dung_id = nd.id
      JOIN goi_tap gt ON dkg.goi_tap_id = gt.id
      WHERE dkg.trang_thai = 'HIEU_LUC'
        AND dkg.ket_thuc IS NOT NULL
        AND dkg.ket_thuc >= CURRENT_DATE
        AND dkg.ket_thuc <= CURRENT_DATE + INTERVAL '7 days'
      ORDER BY dkg.ket_thuc ASC
    `);

    return res.status(200).json({
      inactive_over_14_days: {
        count: inactiveRes.rowCount,
        members: inactiveRes.rows,
      },
      expiring_within_7_days: {
        count: expiringRes.rowCount,
        members: expiringRes.rows,
      },
    });
  } catch (err) {
    console.error('Member alerts error:', err);
    return res.status(500).json({ message: 'Lỗi máy chủ khi lấy danh sách cảnh báo' });
  }
});

module.exports = router;
