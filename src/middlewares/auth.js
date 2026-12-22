
const jwt = require('jsonwebtoken');
const { query } = require('../db');

const JWT_SECRET =
  process.env.JWT_SECRET || 'temporary_dev_secret_do_not_use_in_production';

/**
 * Retrieve a member profile by user ID.
 * @param {number} userId
 * @param {import('pg').PoolClient} [client]
 */
async function getMemberProfile(userId, client = null) {
  const executeQuery = client ? client.query.bind(client) : query;

  const result = await executeQuery(
    'SELECT id, nguoi_dung_id, ma_qr, ngay_sinh, gioi_tinh, trang_thai FROM hoi_vien WHERE nguoi_dung_id = $1',
    [userId]
  );

  return result.rows[0] || null;
}

/**
 * JWT authentication middleware.
 * Extracts the JWT from Authorization: Bearer <token>.
 * Attaches { id, role } to req.user if the token is valid.
 */
function authenticate(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      error: 'Vui lòng đăng nhập',
    });
  }

  const token = authHeader.slice(7).trim();

  if (!token) {
    return res.status(401).json({
      error: 'Token xác thực không hợp lệ',
    });
  }

  try {
    const payload = jwt.verify(token, JWT_SECRET);

    req.user = {
      id: payload.id,
      role: payload.role,
    };

    return next();
  } catch (error) {
    const message =
      error.name === 'TokenExpiredError'
        ? 'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.'
        : 'Token xác thực không hợp lệ.';

    return res.status(401).json({ error: message });
  }
}

/**
 * Authorization middleware based on allowed user roles.
 * @param {...string} allowedRoles - Example: 'ADMIN', 'MEMBER'
 */
function authorize(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        error: 'Chưa xác thực người dùng',
      });
    }

    if (!allowedRoles.includes(req.user.role)) {
      return res.status(403).json({
        error: 'Bạn không có quyền thực hiện thao tác này',
      });
    }

    return next();
  };
}

module.exports = {
  authenticate,
  authorize,
  getMemberProfile,
  JWT_SECRET,
};
