const express = require('express');
const cors = require('cors');
const app = express();

app.use(express.json());
app.use(cors());

// Mock database in-memory
let members = [
    { _id: "1", name: "Nguyễn Văn A", phone: "0901234567", email: "a@gmail.com" },
    { _id: "2", name: "Trần Thị B", phone: "0987654321", email: "b@gmail.com" }
];

// 1. API Đăng nhập giả lập
app.post('/api/auth/login', (req, res) => {
    const { email, matKhau } = req.body;
    console.log("Nhận được yêu cầu đăng nhập từ:", email);

    res.json({
        token: "fake-jwt-token-123456789",
        nguoiDung: {
            id: "admin_01",
            hoTen: "Lương Văn Đô",
            email: email,
            vaiTro: "admin"
        }
    });
});

// 2. API Lấy danh sách gói tập giả lập
app.get('/api/goitap', (req, res) => {
    res.json([
        { _id: "1", tenGoiTap: "Gói Yoga Cơ Bản", giaGoiTap: 300000, thoiHan: 30 },
        { _id: "2", tenGoiTap: "Goi Gym VIP", giaGoiTap: 600000, thoiHan: 30 },
        { _id: "3", tenGoiTap: "Gói Yoga Nâng Cao", giaGoiTap: 1000000, thoiHan: 90 }
    ]);
});

// 3. API Lấy danh sách hội viên
app.get('/api/members', (req, res) => {
    res.json(members);
});

// 4. API Thêm hội viên mới
app.post('/api/members', (req, res) => {
    const { name, phone, email } = req.body;
    console.log("Thêm hội viên mới:", name, phone);
    const newMember = {
        _id: Date.now().toString(),
        name: name || "Không tên",
        phone: phone || "",
        email: email || ""
    };
    members.push(newMember);
    res.json(newMember);
});

// 5. API Lấy danh sách lớp học
app.get('/api/classes', (req, res) => {
    res.json([
        { _id: "1", className: "Yoga Cơ Bản", trainerName: "Cô Mai", schedule: "Thứ 2-4-6, 18:00" },
        { _id: "2", className: "Gym Nâng Cao", trainerName: "Thầy Hùng", schedule: "Thứ 3-5-7, 19:30" }
    ]);
});

// Chạy server ở cổng 3000
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Server đang chạy tại: http://localhost:${PORT}`);
});
