const { Pool } = require('pg');

const useSSL = process.env.DB_SSL !== 'false';

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 10000,
  ssl: useSSL ? { rejectUnauthorized: false } : false,
});

pool.on('error', (err) => {
  console.error('Lỗi kết nối PostgreSQL pool:', err.message);
});

async function query(sql, params = []) {
  return pool.query(sql, params);
}

module.exports = {
  pool,
  query
};
