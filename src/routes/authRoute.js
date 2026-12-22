
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { query, withTransaction } = require('../db');
const { authenticate, JWT_SECRET } = require('../middleware/auth');

const router = express.Router();

function generateToken(user) {
  return jwt.sign(
    { id: user.id, role: user.role },
    JWT_SECRET,
    { expiresIn: '7d' }
  );
}

/**
 * POST /api/auth/register
 * Register a new member account and automatically create
 * a member profile with a QR code.
 */
router.post('/register', async (req, res, next) => {
  try {
    const {
      email,
      password,
      fullName,
      phoneNumber,
      dateOfBirth,
      gender,
    } = req.body;

    if (!email || !password || !fullName) {
      return res.status(400).json({
        error: 'Please provide email, password, and fullName',
      });
    }

    const normalizedEmail = String(email).trim().toLowerCase();

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalizedEmail)) {
      return res.status(400).json({
        error: 'Invalid email format',
      });
    }

    if (String(password).length < 6) {
      return res.status(400).json({
        error: 'Password must contain at least 6 characters',
      });
    }

    const existingUser = await query(
      'SELECT id FROM nguoi_dung WHERE LOWER(email) = $1',
      [normalizedEmail]
    );

    if (existingUser.rowCount > 0) {
      return res.status(409).json({
        error: 'Email is already registered',
      });
    }

    const passwordHash = await bcrypt.hash(String(password), 10);

    const qrCode = `GYM-MEMBER-${Date.now()}-${Math.floor(
      1000 + Math.random() * 9000
    )}`;

    const result = await withTransaction(async (client) => {
      const userResult = await client.query(
        `INSERT INTO nguoi_dung
          (email, mat_khau_hash, ho_ten, sdt, vai_tro)
         VALUES ($1, $2, $3, $4, 'HOI_VIEN')
         RETURNING id, email, ho_ten, sdt, vai_tro, tao_luc`,
        [
          normalizedEmail,
          passwordHash,
          String(fullName).trim(),
          phoneNumber ? String(phoneNumber).trim() : null,
        ]
      );

      const user = userResult.rows[0];

      const memberResult = await client.query(
        `INSERT INTO hoi_vien
          (nguoi_dung_id, ma_qr, ngay_sinh, gioi_tinh)
         VALUES ($1, $2, $3, $4)
         RETURNING id, ma_qr, ngay_sinh, gioi_tinh, trang_thai`,
        [
          user.id,
          qrCode,
          dateOfBirth || null,
          gender ? String(gender).trim() : null,
        ]
      );

      return {
        ...user,
        member: memberResult.rows[0],
      };
    });

    const user = {
      id: result.id,
      email: result.email,
      fullName: result.ho_ten,
      phoneNumber: result.sdt,
      role: result.vai_tro,
      createdAt: result.tao_luc,
      member: {
        id: result.member.id,
        qrCode: result.member.ma_qr,
        dateOfBirth: result.member.ngay_sinh,
        gender: result.member.gioi_tinh,
        status: result.member.trang_thai,
      },
    };

    const token = generateToken(user);

    return res.status(201).json({
      message: 'Member account registered successfully',
      token,
      user,
    });
  } catch (error) {
    return next(error);
  }
});

/**
 * POST /api/auth/login
 * Authenticate both MEMBER and ADMIN accounts.
 */
router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        error: 'Please provide email and password',
      });
    }

    const normalizedEmail = String(email).trim().toLowerCase();

    const userResult = await query(
      `SELECT
         id, email, mat_khau_hash, ho_ten,
         sdt, vai_tro, tao_luc
       FROM nguoi_dung
       WHERE LOWER(email) = $1`,
      [normalizedEmail]
    );

    if (userResult.rowCount === 0) {
      return res.status(401).json({
        error: 'Incorrect email or password',
      });
    }

    const user = userResult.rows[0];

    const isPasswordValid = await bcrypt.compare(
      String(password),
      user.mat_khau_hash
    );

    if (!isPasswordValid) {
      return res.status(401).json({
        error: 'Incorrect email or password',
      });
    }

    let member = null;

    if (user.vai_tro === 'HOI_VIEN') {
      const memberResult = await query(
        `SELECT
           id, ma_qr, ngay_sinh, gioi_tinh, trang_thai
         FROM hoi_vien
         WHERE nguoi_dung_id = $1`,
        [user.id]
      );

      const memberData = memberResult.rows[0] || null;

      if (memberData) {
        member = {
          id: memberData.id,
          qrCode: memberData.ma_qr,
          dateOfBirth: memberData.ngay_sinh,
          gender: memberData.gioi_tinh,
          status: memberData.trang_thai,
        };
      }
    }

    const responseUser = {
      id: user.id,
      email: user.email,
      fullName: user.ho_ten,
      phoneNumber: user.sdt,
      role: user.vai_tro,
      createdAt: user.tao_luc,
      ...(member
        ? {
            member,
            memberId: member.id,
            qrCode: member.qrCode,
          }
        : {}),
    };

    const token = generateToken(responseUser);

    return res.status(200).json({
      token,
      user: responseUser,
    });
  } catch (error) {
    return next(error);
  }
});

/**
 * GET /api/auth/me
 * Get the authenticated user's profile and QR code (if applicable).
 */
router.get('/me', authenticate, async (req, res, next) => {
  try {
    const result = await query(
      `SELECT
         nd.id,
         nd.email,
         nd.ho_ten,
         nd.sdt,
         nd.vai_tro,
         nd.tao_luc,
         hv.id AS hoi_vien_id,
         hv.ma_qr,
         hv.ngay_sinh,
         hv.gioi_tinh,
         hv.trang_thai AS trang_thai_hoi_vien
       FROM nguoi_dung nd
       LEFT JOIN hoi_vien hv
         ON hv.nguoi_dung_id = nd.id
       WHERE nd.id = $1`,
      [req.user.id]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({
        error: 'User account not found',
      });
    }

    const row = result.rows[0];

    const responseUser = {
      id: row.id,
      email: row.email,
      fullName: row.ho_ten,
      phoneNumber: row.sdt,
      role: row.vai_tro,
      createdAt: row.tao_luc,
      ...(row.hoi_vien_id
        ? {
            memberId: row.hoi_vien_id,
            qrCode: row.ma_qr,
            dateOfBirth: row.ngay_sinh,
            gender: row.gioi_tinh,
            memberStatus: row.trang_thai_hoi_vien,
          }
        : {}),
    };

    return res.status(200).json({
      user: responseUser,
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
