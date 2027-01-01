import 'dart:async';

import 'package:flutter/material.dart';
import 'services/gym_api_service.dart';

void main() {
  runApp(const GymAdminApp());
}

class GymAdminApp extends StatelessWidget {
  const GymAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym & Yoga Admin',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0284C7),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: const AdminLoginScreen(),
    );
  }
}

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Vui lòng nhập email và mật khẩu.');
      return;
    }
    if (email.toLowerCase() != 'admin@gymyoga.vn' || password != '123456') {
      setState(() =>
          _error = 'Chỉ tài khoản quản trị mới được đăng nhập ứng dụng này.');
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminDashboard()),
    );
  }

  Future<void> _showRegisterDialog() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    final result = await showModalBottomSheet<Map<String, dynamic>?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Đăng ký tài khoản',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final email = emailController.text.trim();
                  final password = passwordController.text;
                  if (name.isEmpty || email.isEmpty || password.length < 6) {
                    return;
                  }
                  Navigator.pop(sheetContext, {
                    'name': name,
                    'email': email,
                    'password': password,
                  });
                },
                child: const Text('Tạo tài khoản'),
              ),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();

    if (result != null && mounted) {
      setState(() {
        _emailController.text = result['email']!;
        _passwordController.text = result['password']!;
        _error = 'Đã tạo tài khoản. Nhấn Đăng nhập để tiếp tục.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      size: 52,
                      color: Color(0xFF059669),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Gym & Yoga Management',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Đăng nhập Quản trị',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _login,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: const Color(0xFF059669),
                      ),
                      child: const Text(
                        'Đăng nhập',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _showRegisterDialog,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: const Text('Đăng ký'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final GymApiService _api = GymApiService();
  final TextEditingController _adminCheckInQrController =
      TextEditingController();
  String _adminCheckInResult = '';
  Timer? _syncTimer;
  bool _isSyncing = false;
  DateTime? _lastSyncAt;
  Map<String, dynamic>? _reportAlerts;

  final List<String> _branches = ['Chi nhánh Quận 1', 'Chi nhánh Thủ Đức'];
  final List<String> _packages = [
    'Gói Gym tháng',
    'Gói Yoga 12 buổi',
    'Gói All-in-One',
  ];
  final List<String> _schedules = [
    '06:00 - Yoga buổi sáng',
    '18:30 - Gym cá nhân',
  ];
  final List<Map<String, dynamic>> _members = [
    {
      'name': 'Huỳnh Ngọc Lâm',
      'code': 'hoivien1@gymyoga.vn',
      'status': 'HOI_VIEN',
      'height': '175 cm',
      'weight': '72.5 kg',
      'body_fat': '18%',
      'assessment': 'Tăng cơ tốt • Cần chú ý hạn chế nước ngọt',
    },
    {
      'name': 'Lương Văn Đô',
      'code': 'hoivien2@gymyoga.vn',
      'status': 'HOI_VIEN',
      'height': '168 cm',
      'weight': '58.2 kg',
      'body_fat': '22%',
      'assessment': 'Thể trạng linh hoạt • Nên tăng sức bền yoga',
    },
    {
      'name': 'Trần Nguyễn Đức Anh',
      'code': 'hoivien3@gymyoga.vn',
      'status': 'HOI_VIEN',
      'height': '172 cm',
      'weight': '61.8 kg',
      'body_fat': '20%',
      'assessment': 'Phục hồi tốt • Duy trì lịch tập đều đặn',
    },
  ];
  final List<String> _promotions = [
    'Giảm 15% gói Yoga tháng đầu',
  ];
  final List<Map<String, dynamic>> _facilities = [
    {
      'name': 'Phòng Gym Quận 1',
      'address': 'Chi nhánh Quận 1',
      'area': '320 m²',
      'equipment': 'Treadmill, máy tạ, xe đạp',
      'condition': 'Hoạt động tốt',
    },
    {
      'name': 'Phòng Yoga Thủ Đức',
      'address': 'Chi nhánh Thủ Đức',
      'area': '180 m²',
      'equipment': 'Thảm Yoga, bóng, khăn tập',
      'condition': 'Đang bảo trì',
    },
  ];
  final List<Map<String, dynamic>> _trainers = [
    {
      'id': 1,
      'name': 'HLV Minh Anh',
      'specialty': 'Yoga, Power Yoga',
      'branch': 'Chi nhánh Quận 1',
      'experience': '5 năm kinh nghiệm',
      'description':
          'Huấn luyện kỹ thuật thở, thăng bằng và linh hoạt cơ thể.',
    },
    {
      'id': 2,
      'name': 'HLV Quốc Bảo',
      'specialty': 'Gym, Tăng sức mạnh',
      'branch': 'Chi nhánh Thủ Đức',
      'experience': '7 năm kinh nghiệm',
      'description':
          'Thiết kế lịch tập giảm mỡ và tăng cơ cá nhân.',
    },
  ];
  final List<Map<String, dynamic>> _trainerReviews = [];
  final List<Map<String, dynamic>> _trainerAssignments = [];
  final List<Map<String, dynamic>> _managementBranches = [];
  final List<Map<String, dynamic>> _managementRooms = [];
  final List<Map<String, dynamic>> _managementPlans = [];
  final List<Map<String, dynamic>> _managementClasses = [];
  final List<Map<String, dynamic>> _liveSessions = [];

  String _selectedPage = 'Tổng quan';
  DateTime _selectedDate = DateTime(2026, 12, 27);
  final List<Map<String, dynamic>> _upcomingBookings = [
    {
      'time': '06:30',
      'title': 'Yoga buổi sáng',
      'member': 'Nguyễn Văn An',
      'branch': 'Chi nhánh Quận 1',
      'status': 'Đã đặt',
      'color': '0xFF0EA5E9',
    },
    {
      'time': '09:00',
      'title': 'Gym tăng sức mạnh',
      'member': 'Trần Thị Bình',
      'branch': 'Chi nhánh Thủ Đức',
      'status': 'Đã đặt',
      'color': '0xFFF97316',
    },
    {
      'time': '18:30',
      'title': 'Yoga toàn thân',
      'member': 'Lê Minh Anh',
      'branch': 'Chi nhánh Quận 1',
      'status': 'Danh sách chờ',
      'color': '0xFF8B5CF6',
    },
  ];

  static const _menuItems = [
    {'title': 'Tổng quan', 'icon': Icons.dashboard_outlined},
    {'title': 'Lịch trình', 'icon': Icons.calendar_month_outlined},
    {'title': 'Cơ sở & Chi nhánh', 'icon': Icons.meeting_room_outlined},
    {'title': 'Gói tập', 'icon': Icons.fitness_center_outlined},
    {'title': 'Ưu đãi hội viên mới', 'icon': Icons.card_giftcard_outlined},
    {'title': 'Danh sách hội viên', 'icon': Icons.people_outline},
    {'title': 'Huấn luyện viên', 'icon': Icons.sports_gymnastics},
    {'title': 'Quản lý vận hành', 'icon': Icons.domain},
    {'title': 'Check-in QR', 'icon': Icons.qr_code_scanner},
    {'title': 'Cảnh báo hội viên', 'icon': Icons.notifications_outlined},
    {'title': 'Báo cáo & thống kê', 'icon': Icons.bar_chart},
  ];

  @override
  void initState() {
    super.initState();
    _syncAllData(showSnack: false);
    // Tự động đồng bộ 2 chiều với App Client mỗi 8 giây
    _syncTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted && !_isSyncing) {
        _syncAllData(showSnack: false);
      }
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _adminCheckInQrController.dispose();
    _api.dispose();
    super.dispose();
  }

  Future<void> _syncAllData({bool showSnack = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      await Future.wait([
        _loadPublicContent(),
        _loadTrainers(),
        _loadReportAlerts(),
        _loadManagement(),
        _loadLiveSessions(),
      ]);
      if (!mounted) return;
      setState(() => _lastSyncAt = DateTime.now());
      if (showSnack) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đồng bộ dữ liệu mới nhất từ server')),
        );
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _loadLiveSessions() async {
    final response = await _api.getSessions();
    if (!mounted || !response.isOk) return;
    final raw = response.data;
    final List list = raw is List
        ? raw
        : (raw is Map && raw['sessions'] is List
            ? raw['sessions'] as List
            : (raw is Map && raw['data'] is List ? raw['data'] as List : const []));

    setState(() {
      _liveSessions
        ..clear()
        ..addAll(
          list.whereType<Map<String, dynamic>>().map(
                (item) => item.map((k, v) => MapEntry(k.toString(), v)),
              ),
        );
    });
  }

  Future<void> _loadManagement() async {
    final response = await _api.getManagement();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final data = response.data as Map;
    final management =
        data['management'] is Map ? data['management'] as Map : null;
    if (management == null) return;
    setState(() {
      _replaceManagementMaps(_managementBranches, management['branches']);
      _replaceManagementMaps(_managementRooms, management['rooms']);
      _replaceManagementMaps(_managementPlans, management['plans']);
      _replaceManagementMaps(_managementClasses, management['classes']);
    });
  }

  void _replaceManagementMaps(List<Map<String, dynamic>> target, dynamic values) {
    if (values is! List) return;
    target
      ..clear()
      ..addAll(
        values.whereType<Map<String, dynamic>>().map(
              (item) => item.map((key, value) => MapEntry(key.toString(), value)),
            ),
      );
  }

  Future<void> _loadReportAlerts() async {
    final response = await _api.getMemberAlerts();
    if (!mounted || !response.isOk || response.data is! Map) return;
    setState(() {
      _reportAlerts = (response.data as Map).map(
        (key, value) => MapEntry(key.toString(), value),
      );
    });
  }

  Future<void> _loadTrainers() async {
    final response = await _api.getTrainers();
    final assignmentResponse = await _api.getTrainerAssignments();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final data = response.data as Map;
    setState(() {
      if (data['trainers'] is List) {
        _trainers
          ..clear()
          ..addAll(
            (data['trainers'] as List).whereType<Map<String, dynamic>>().map(
                  (item) => item.map((key, value) => MapEntry(key.toString(), value)),
                ),
          );
      }
      if (data['reviews'] is List) {
        _trainerReviews
          ..clear()
          ..addAll(
            (data['reviews'] as List).whereType<Map<String, dynamic>>().map(
                  (item) => item.map((key, value) => MapEntry(key.toString(), value)),
                ),
          );
      }
      if (assignmentResponse.isOk &&
          assignmentResponse.data is Map &&
          (assignmentResponse.data as Map)['assignments'] is List) {
        _trainerAssignments
          ..clear()
          ..addAll(
            ((assignmentResponse.data as Map)['assignments'] as List)
                .whereType<Map<String, dynamic>>()
                .map(
                  (item) => item.map((key, value) => MapEntry(key.toString(), value)),
                ),
          );
      }
    });
  }

  Future<void> _loadPublicContent() async {
    final response = await _api.getPublicContent();
    if (!mounted || !response.isOk || response.data is! Map) return;

    final content = response.data['content'];
    if (content is! Map) return;

    setState(() {
      _replaceStrings(_branches, content['branches']);
      _replaceStrings(_packages, content['packages']);
      _replaceStrings(_schedules, content['schedules']);
      _replaceStrings(_promotions, content['promotions']);
      _members
        ..clear()
        ..addAll(_parseMembers(content['members']));
      _facilities
        ..clear()
        ..addAll(_parseFacilities(content['facilities']));
    });
  }

  void _replaceStrings(List<String> target, dynamic values) {
    if (values is! List) return;
    target
      ..clear()
      ..addAll(values.whereType<String>().toList());
  }

  List<Map<String, dynamic>> _parseFacilities(dynamic values) {
    if (values is! List) return [];
    return values
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => item.map(
            (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
          ),
        )
        .toList();
  }

  List<Map<String, dynamic>> _parseMembers(dynamic values) {
    if (values is! List) return [];
    return values
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => item.map(
            (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
          ),
        )
        .toList();
  }

  Future<void> _savePublicContent() async {
    final res = await _api.updatePublicContent(
      branches: _branches,
      packages: _packages,
      schedules: _schedules,
      promotions: _promotions,
      facilities: _facilities.map((e) => e.map((k, v) => MapEntry(k, v.toString()))).toList(),
      members: _members,
    );
    if (!mounted) return;
    if (res.isOk) {
      await _loadPublicContent();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu & đồng bộ với App Client')),
      );
    }
  }

  Future<void> _saveManagement() async {
    final res = await _api.updateManagement(
      branches: _managementBranches,
      rooms: _managementRooms,
      trainers: _trainers,
      plans: _managementPlans,
      classes: _managementClasses,
    );
    if (!mounted) return;
    if (res.isOk) {
      await Future.wait([_loadManagement(), _loadLiveSessions()]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã cập nhật vận hành & đồng bộ Client')),
      );
    }
  }

  void _selectPage(String title) {
    Navigator.of(context).pop();
    setState(() => _selectedPage = title);
  }

  String _syncStatusText() {
    final t = _lastSyncAt;
    if (t == null) return 'Đang đồng bộ...';
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final ss = t.second.toString().padLeft(2, '0');
    return 'Sync $hh:$mm:$ss';
  }

  // Giữ nguyên các hàm UI & dialog của bạn, chỉ thêm mục hiển thị _liveSessions ở Tổng quan
  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 180,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/promotion_banner.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xE00F172A), Color(0x660F172A)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFF059669),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Quản trị viên',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      'admin@gymyoga.vn',
                      style: TextStyle(color: Color(0xFFF1F5F9)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final item in _menuItems)
                    ListTile(
                      leading: Icon(item['icon'] as IconData),
                      title: Text(item['title'] as String),
                      selected: _selectedPage == item['title'],
                      selectedTileColor: const Color(0xFFE0F2FE),
                      selectedColor: const Color(0xFF0284C7),
                      onTap: () => _selectPage(item['title'] as String),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFDC2626)),
              title: const Text(
                'Đăng xuất',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview() {
    return RefreshIndicator(
      onRefresh: () => _syncAllData(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard(
                'Chi nhánh',
                '${_branches.length}',
                Icons.location_on,
                const [Color(0xFF0369A1), Color(0xFF38BDF8)],
              ),
              _statCard(
                'Buổi học Live',
                '${_liveSessions.length}',
                Icons.event_available,
                const [Color(0xFF047857), Color(0xFF34D399)],
              ),
              _statCard(
                'Gói tập',
                '${_packages.length}',
                Icons.fitness_center,
                const [Color(0xFFC2410C), Color(0xFFFB923C)],
              ),
              _statCard(
                'Hội viên',
                '${_members.length}',
                Icons.people,
                const [Color(0xFF6D28D9), Color(0xFFA78BFA)],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Buổi học đồng bộ trực tiếp (từ Server)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_liveSessions.isEmpty)
                    const Text('Chưa có buổi học trực tiếp từ API.')
                  else
                    for (final s in _liveSessions.take(5))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.sync, color: Color(0xFF0284C7)),
                        title: Text('${s['ten_lop'] ?? s['name'] ?? 'Buổi học'}'),
                        subtitle: Text(
                          'Đã đặt: ${s['so_luong_dat'] ?? s['booked'] ?? 0}'
                          ' • Trạng thái: ${s['trang_thai'] ?? 'MO'}',
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final booking in _upcomingBookings)
            _buildUpcomingBookingCard(booking),
        ],
      ),
    );
  }

  Widget _buildUpcomingBookingCard(Map<String, dynamic> booking) {
    final color = Color(int.parse(booking['color']!));
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: const Icon(Icons.schedule, color: Colors.white)),
        title: Text('${booking['time']} • ${booking['title']}'),
        subtitle: Text('${booking['member']} • ${booking['branch']}'),
        trailing: Chip(label: Text(booking['status']!)),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, List<Color> colors) {
    return SizedBox(
      width: 170,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_selectedPage, style: const TextStyle(fontSize: 17)),
            Text(_syncStatusText(), style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Đồng bộ ngay',
            onPressed: () => _syncAllData(showSnack: true),
            icon: const Icon(Icons.sync),
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildOverview(),
    );
  }
}
