require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { truyVan } = require('./db');
const authRoutes = require('./routes/auth');
const apiRoutes = require('./routes/api');

const app = express();
app.use(express.json({ limit: '10mb' }));
app.use(cors());

app.get('/health', async (req, res) => {
  try {
    await truyVan('SELECT 1');
    res.json({ status: 'OK', db: 'connected' });
  } catch (e) {
    res.status(500).json({ status: 'ERROR', loi: 'Không kết nối được CSDL' });
  }
});

app.get('/api/health', (req, res) => res.redirect(307, '/health'));

app.use('/auth', authRoutes);
app.use('/api/auth', authRoutes);
app.use('/api', apiRoutes);

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ loi: 'Lỗi máy chủ' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Backend đang chạy tại cổng ${PORT}`);
});
