const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { truyVan, trongGiaoDich } = require('../db');

const router = express.Router();

async function xuLyDangKy(req, res, next) {
  const email = (req.body.email || '').trim().toLowerCase();
  const matKhau = req.body.matKhau || req.body.password || '';
  const hoTen = (req.body.hoTen || req.body.fullName || 'Hội viên mới').trim();
  const sdt = (req.body.sdt || req.body.phoneNumber || '').trim();

  if (!email || !matKhau) {
    return res.status(400).json({ loi: 'Thiếu email hoặc mật khẩu' });
  }

  const hash = await bcrypt.hash(matKhau, 10);
  try {
    const user = await trongGiaoDich(async (client) => {
      const r = await client.query(
        `INSERT INTO nguoi_dung (email, mat_khau_hash, ho_ten, sdt, vai_tro)
         VALUES ($1, $2, $3, $4, 'HOI_VIEN')
         RETURNING id, email, ho_ten, sdt, vai_tro`,
        [email, hash, hoTen, sdt || null]
      );
      const u = r.rows[0];
      const maQr = `GYM-HV-${u.id}`;
      await client.query(
        `INSERT INTO hoi_vien (nguoi_dung_id, ho_ten, sdt, ma_qr)
         VALUES ($1, $2, $3, $4)`,
        [u.id, hoTen, sdt || null, maQr]
      );
      return { ...u, ma_qr: maQr };
    });

    res.status(201).json({
      id: user.id,
      email: user.email,
      hoTen: user.ho_ten,
      vaiTro: user.vai_tro,
      data: { user },
    });
  } catch (e) {
    if (e.code === '23505') return res.status(409).json({ loi: 'Email đã tồn tại' });
    next(e);
  }
}

async function xuLyDangNhap(req, res, next) {
  const email = (req.body.email || '').trim().toLowerCase();
  const matKhau = req.body.matKhau || req.body.password || '';
  if (!email || !matKhau) {
    return res.status(400).json({ loi: 'Thiếu email hoặc mật khẩu' });
  }

  try {
    const r = await truyVan(
      `SELECT nd.id, nd.email, nd.mat_khau_hash, nd.ho_ten, nd.sdt, nd.vai_tro, hv.ma_qr
       FROM nguoi_dung nd
       LEFT JOIN hoi_vien hv ON hv.nguoi_dung_id = nd.id
       WHERE LOWER(nd.email) = $1`,
      [email]
    );
    const u = r.rows[0];
    if (!u || !(await bcrypt.compare(matKhau, u.mat_khau_hash))) {
      return res.status(401).json({ loi: 'Email hoặc mật khẩu không đúng' });
    }

    const secret = process.env.JWT_SECRET || 'dev-secret';
    const token = jwt.sign({ id: u.id, vaiTro: u.vai_tro }, secret, { expiresIn: '7d' });
    res.json({
      token,
      nguoiDung: { id: u.id, hoTen: u.ho_ten, vaiTro: u.vai_tro, maQr: u.ma_qr },
      user: {
        id: u.id,
        email: u.email,
        fullName: u.ho_ten,
        role: u.vai_tro,
        phoneNumber: u.sdt,
        qrCode: u.ma_qr,
      },
    });
  } catch (e) {
    next(e);
  }
}

router.post('/dang-ky', xuLyDangKy);
router.post('/register', xuLyDangKy);
router.post('/dang-nhap', xuLyDangNhap);
router.post('/login', xuLyDangNhap);

module.exports = router;
