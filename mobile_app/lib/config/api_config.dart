class ApiConfig {
  static const String baseUrl = 'https://int4211-gym-yoga-api.onrender.com/api';
  // Đổi thành 90s để tránh timeout khi Render Free thức dậy
  static const Duration timeout = Duration(seconds: 90);

  // Tùy chọn: dùng cho endpoint kiểm tra sức khỏe nếu /health nằm ngoài /api
  static const String healthUrl = 'https://int4211-gym-yoga-api.onrender.com/health';
}