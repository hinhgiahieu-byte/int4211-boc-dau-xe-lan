const express = require('express');
const cors = require('cors');
const app = express();

app.use(express.json({ limit: '10mb' }));
app.use(cors());

const state = {
  users: [
    {
      id: 1,
      email: 'admin@gymyoga.vn',
      password: '123',
      fullName: 'Quản trị viên',
      role: 'ADMIN',
      qrCode: 'GYM-ADMIN-01',
      assignedTrainerId: 0,
    },
    {
      id: 101,
      email: 'hoivien1@gymyoga.vn',
      password: '123456',
      fullName: 'Hội viên 1',
      role: 'HOI_VIEN',
      phoneNumber: '0901234567',
      qrCode: 'GYM-HV-101',
      assignedTrainerId: 1,
    },
  ],
  content: {
    branches: ['Chi nhánh Quận 1', 'Chi nhánh Bình Tân'],
    packages: ['Yoga Cơ Bản - 300k', 'Gym VIP - 600k'],
    promotions: ['Giảm 20% tháng đầu cho hội viên mới'],
    facilities: [
      { id: 1, name: 'Phòng Yoga A', address: 'Quận 1', condition: 'Đạt chuẩn' },
    ],
    members: [
      { id: 101, name: 'Hội viên 1', email: 'hoivien1@gymyoga.vn', phone: '0901234567' },
    ],
  },
  trainers: [
    { id: 1, name: 'Cô Mai', specialty: 'Yoga', branch: 'Chi nhánh Quận 1' },
    { id: 2, name: 'Thầy Hùng', specialty: 'Gym', branch: 'Chi nhánh Bình Tân' },
  ],
  assignments: [
    { memberId: 101, trainerId: 1, trainerName: 'Cô Mai' },
  ],
  trainerReviews: [],
  management: {
    classes: [
      { id: 1, name: 'Yoga Cơ Bản', schedule: 'T2-T4-T6 18:00', branch: 'Chi nhánh Quận 1' },
      { id: 2, name: 'Gym Nâng Cao', schedule: 'T3-T5-T7 19:30', branch: 'Chi nhánh Bình Tân' },
    ],
  },
  sessions: [
    {
      id: 1,
      class_name: 'Yoga Cơ Bản',
      trainer: 'Cô Mai',
      session_date: '2027-01-05',
      start_time: '18:00',
      end_time: '19:00',
      capacity: 15,
      booked_count: 2,
    },
    {
      id: 2,
      class_name: 'Gym Nâng Cao',
      trainer: 'Thầy Hùng',
      session_date: '2027-01-06',
      start_time: '19:30',
      end_time: '20:30',
      capacity: 10,
      booked_count: 10,
    },
  ],
  bookings: [],
  waitlist: [],
  checkIns: [],
  workouts: [],
  metrics: [],
  alerts: [],
};

// Health
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Gym & Yoga API running' });
});

// Auth
app.post('/api/auth/login', (req, res) => {
  const email = (req.body.email || '').trim().toLowerCase();
  const password = req.body.password ?? req.body.matKhau ?? '';
  const found = state.users.find(
    (u) => u.email.toLowerCase() === email && (!password || u.password === password)
  );
  if (!found) {
    return res.status(401).json({ message: 'Email hoặc mật khẩu không chính xác.' });
  }
  const { password: _, ...safeUser } = found;
  res.json({ token: 'demo-token', user: safeUser });
});

app.post('/api/auth/register', (req, res) => {
  const email = (req.body.email || '').trim().toLowerCase();
  if (!email) return res.status(400).json({ message: 'Thiếu email.' });
  if (state.users.some((u) => u.email.toLowerCase() === email)) {
    return res.status(409).json({ message: 'Email đã tồn tại.' });
  }
  const id = Date.now();
  const user = {
    id,
    email,
    password: req.body.password || '123456',
    fullName: req.body.fullName || 'Hội viên mới',
    phoneNumber: req.body.phoneNumber || '',
    role: 'HOI_VIEN',
    qrCode: `GYM-HV-${id}`,
    assignedTrainerId: 0,
  };
  state.users.push(user);
  state.content.members.push({
    id,
    name: user.fullName,
    email: user.email,
    phone: user.phoneNumber,
  });
  const { password: _, ...safeUser } = user;
  res.status(201).json({ data: { user: safeUser } });
});

// Content (Admin & Client sync)
app.get('/api/content', (req, res) => {
  res.json({ content: state.content, data: state.content });
});

app.put('/api/content', (req, res) => {
  state.content = { ...state.content, ...(req.body.content || req.body) };
  res.json({ content: state.content, data: state.content });
});

// Trainers & Assignments & Reviews
app.get('/api/trainers', (req, res) => {
  res.json({ trainers: state.trainers, reviews: state.trainerReviews });
});

app.post('/api/trainers', (req, res) => {
  const item = { id: Date.now(), ...req.body };
  state.trainers.push(item);
  res.status(201).json({ data: item, trainers: state.trainers });
});

app.get('/api/trainers/assignments', (req, res) => {
  res.json({ assignments: state.assignments });
});

app.get('/api/trainers/reviews', (req, res) => {
  res.json({ reviews: state.trainerReviews });
});

app.post('/api/trainers/reviews', (req, res) => {
  const review = {
    id: Date.now(),
    replies: [],
    createdAt: new Date().toISOString(),
    ...req.body,
  };
  state.trainerReviews.push(review);
  res.status(201).json({ data: review, reviews: state.trainerReviews });
});

app.post('/api/trainers/reviews/:reviewId/reply', (req, res) => {
  const review = state.trainerReviews.find((r) => String(r.id) === String(req.params.reviewId));
  if (!review) return res.status(404).json({ message: 'Không tìm thấy đánh giá.' });
  const reply = { id: Date.now(), createdAt: new Date().toISOString(), ...req.body };
  review.replies = review.replies || [];
  review.replies.push(reply);
  res.status(201).json({ data: reply, review });
});

// Storage upload stub
app.post('/api/storage/upload', (req, res) => {
  res.status(201).json({ url: 'https://example.com/mock-upload.jpg', ok: true });
});

// Management
app.get('/api/management', (req, res) => {
  res.json({ management: state.management, data: state.management });
});

app.put('/api/management', (req, res) => {
  state.management = { ...state.management, ...(req.body.management || req.body) };
  res.json({ management: state.management, data: state.management });
});

// Bookings & Sessions & Waitlist & QR Check-in
app.get('/api/bookings/sessions', (req, res) => {
  res.json({ sessions: state.sessions });
});

app.post('/api/bookings/waitlist/:sessionId', (req, res) => {
  const entry = {
    id: Date.now(),
    sessionId: Number(req.params.sessionId),
    ...req.body,
    createdAt: new Date().toISOString(),
  };
  state.waitlist.push(entry);
  res.status(201).json({ data: entry, message: 'Đã vào danh sách chờ' });
});

app.get('/api/bookings', (req, res) => {
  const memberId = Number(req.query.memberId || req.query.member_id || 0);
  const list = memberId
    ? state.bookings.filter((b) => Number(b.hoi_vien_id ?? b.member_id ?? 0) === memberId)
    : state.bookings;
  res.json({ bookings: list });
});

app.post('/api/bookings', (req, res) => {
  const buoiHocId = Number(req.body.buoiHocId || req.body.buoi_hoc_id || req.body.session_id || 0);
  const hoiVienId = Number(req.body.hoiVienId || req.body.hoi_vien_id || req.body.member_id || 0);
  const session = state.sessions.find((s) => Number(s.id) === buoiHocId);
  const isFull = session && session.booked_count >= session.capacity;
  const booking = {
    id: Date.now(),
    buoi_hoc_id: buoiHocId,
    hoi_vien_id: hoiVienId,
    trang_thai: isFull ? 'CHO' : 'DA_DAT',
    dat_luc: new Date().toISOString(),
  };
  state.bookings.push(booking);
  if (session && !isFull) session.booked_count += 1;
  res.status(201).json({ data: booking, message: 'Đã đặt chỗ' });
});

app.post('/api/bookings/:bookingId/cancel', (req, res) => {
  const id = Number(req.params.bookingId);
  const booking = state.bookings.find((b) => Number(b.id) === id);
  if (!booking) return res.status(404).json({ message: 'Không tìm thấy phiếu đặt chỗ.' });
  const prev = booking.trang_thai;
  booking.trang_thai = 'DA_HUY';
  const session = state.sessions.find((s) => Number(s.id) === Number(booking.buoi_hoc_id));
  if (session && prev === 'DA_DAT' && session.booked_count > 0) {
    session.booked_count -= 1;
  }
  res.json({ data: booking });
});

app.post('/api/check-ins/qr', (req, res) => {
  const record = { id: Date.now(), checkedInAt: new Date().toISOString(), ...req.body };
  state.checkIns.push(record);
  res.status(201).json({ data: record, message: 'Check-in thành công' });
});

// Alerts
app.get('/api/alerts/members', (req, res) => {
  res.json({ alerts: state.alerts });
});

// Personal (workouts, metrics, bookings)
app.get('/api/personal/workouts', (req, res) => {
  const memberId = Number(req.query.member_id || 0);
  res.json({ workouts: state.workouts.filter((w) => !memberId || Number(w.member_id) === memberId) });
});

app.post('/api/personal/workouts', (req, res) => {
  const item = { id: Date.now(), createdAt: new Date().toISOString(), ...req.body };
  state.workouts.push(item);
  res.status(201).json({ data: item });
});

app.get('/api/personal/metrics', (req, res) => {
  const memberId = Number(req.query.member_id || 0);
  res.json({ metrics: state.metrics.filter((m) => !memberId || Number(m.member_id) === memberId) });
});

app.post('/api/personal/metrics', (req, res) => {
  const item = { id: Date.now(), recordedAt: new Date().toISOString(), ...req.body };
  state.metrics.push(item);
  res.status(201).json({ data: item });
});

app.get('/api/personal/bookings', (req, res) => {
  const memberId = Number(req.query.member_id || 0);
  const list = memberId
    ? state.bookings.filter((b) => Number(b.hoi_vien_id ?? b.member_id ?? 0) === memberId)
    : state.bookings;
  res.json({ bookings: list });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server đang chạy tại: http://localhost:${PORT}`);
});
