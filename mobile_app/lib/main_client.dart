import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/gym_api_service.dart';

void main() {
  runApp(const GymClientApp());
}

class GymClientApp extends StatelessWidget {
  const GymClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gym & Yoga Client',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0284C7),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      ),
      home: const ClientLoginScreen(),
    );
  }
}

class ClientLoginScreen extends StatefulWidget {
  const ClientLoginScreen({super.key});

  @override
  State<ClientLoginScreen> createState() => _ClientLoginScreenState();
}

class _ClientLoginScreenState extends State<ClientLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  static const _demoMembers = [
    {
      'id': 1,
      'name': 'Huỳnh Ngọc Lâm',
      'email': 'hoivien1@gymyoga.vn',
      'qr': 'QR-HV-0001',
    },
    {
      'id': 2,
      'name': 'Lương Văn Đô',
      'email': 'hoivien2@gymyoga.vn',
      'qr': 'QR-HV-0002',
    },
    {
      'id': 3,
      'name': 'Trần Nguyễn Đức Anh',
      'email': 'hoivien3@gymyoga.vn',
      'qr': 'QR-HV-0003',
    },
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showRegisterMemberForm() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();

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
              'Tạo tài khoản hội viên',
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
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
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
                  final phone = phoneController.text.trim();
                  if (name.isEmpty ||
                      email.isEmpty ||
                      password.length < 6 ||
                      phone.isEmpty) {
                    return;
                  }
                  Navigator.pop(sheetContext, {
                    'name': name,
                    'email': email,
                    'password': password,
                    'phone': phone,
                  });
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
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
    phoneController.dispose();

    if (result == null || !mounted) return;

    final api = GymApiService();
    final response = await api.register(
      email: result['email']!,
      password: result['password']!,
      fullName: result['name']!,
      phoneNumber: result['phone'],
    );
    api.dispose();
    if (!mounted) return;

    final qr = response.isOk
        ? 'GYM-MEMBER-${DateTime.now().millisecondsSinceEpoch}'
        : 'GYM-MEMBER-NEW';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('new_member_${result['email']}', true);
    await prefs.setBool('promotion_used_$qr', false);

    _openDashboard(
      isGuest: false,
      memberId: 1,
      memberName: result['name']!,
      memberEmail: result['email']!,
      memberQr: qr,
      isNewMember: true,
    );
  }

  void _openDashboard({
    required bool isGuest,
    int memberId = 1,
    String memberName = 'Hội viên',
    String memberEmail = '',
    String memberQr = '',
    bool isNewMember = false,
    int assignedTrainerId = 0,
  }) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ClientDashboard(
          isGuest: isGuest,
          memberId: memberId,
          memberName: memberName,
          memberEmail: memberEmail,
          memberQr: memberQr,
          isNewMember: isNewMember,
          assignedTrainerId: assignedTrainerId,
        ),
      ),
    );
  }

  Future<void> _loginMember() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Vui lòng nhập email và mật khẩu.');
      return;
    }

    final demoMember = _demoMembers
        .where((member) => member['email'] == email.toLowerCase())
        .firstOrNull;

    if (password == '123456' && demoMember != null) {
      _openDashboard(
        isGuest: false,
        memberId: demoMember['id'] as int,
        memberName: demoMember['name'] as String,
        memberEmail: demoMember['email'] as String,
        memberQr: demoMember['qr'] as String,
      );
      return;
    }

    final api = GymApiService();
    final response = await api.login(email: email, password: password);
    api.dispose();
    if (!mounted) return;

    if (!response.isOk) {
      setState(() => _error = 'Email hoặc mật khẩu không chính xác.');
      return;
    }

    final data = response.data;
    final user = data is Map<String, dynamic> ? data['user'] : null;
    final role = user is Map<String, dynamic>
        ? (user['role'] ?? user['vai_tro'])
        : null;
    if (role != null &&
        role.toString() != 'HOI_VIEN' &&
        role.toString() != 'MEMBER') {
      setState(() => _error = 'Tài khoản này không thuộc app Hội viên.');
      return;
    }

    final memberId = user is Map<String, dynamic>
        ? int.tryParse((user['id'] ?? user['hoi_vien_id'] ?? 1).toString()) ?? 1
        : 1;
    final name = user is Map<String, dynamic>
        ? (user['fullName'] ?? user['ho_ten'] ?? 'Hội viên').toString()
        : 'Hội viên';
    final qr = user is Map<String, dynamic>
        ? (user['qrCode'] ?? user['ma_qr'] ?? '').toString()
        : '';
    final assignedTrainerId = user is Map<String, dynamic>
        ? int.tryParse((user['assignedTrainerId'] ?? 0).toString()) ?? 0
        : 0;

    _openDashboard(
      isGuest: false,
      memberId: memberId,
      memberName: name,
      memberEmail: email,
      memberQr: qr,
      assignedTrainerId: assignedTrainerId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF0EA5E9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.sports_gymnastics,
                        size: 58,
                        color: Color(0xFF0284C7),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Gym & Yoga Client',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Đăng nhập Hội viên',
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
                        onSubmitted: (_) => _loginMember(),
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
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
                        onPressed: _loginMember,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: const Text(
                          'Đăng nhập Hội viên',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _showRegisterMemberForm,
                        icon: const Icon(Icons.person_add_alt),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        label: const Text('Đăng ký tài khoản hội viên mới'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _openDashboard(isGuest: true),
                        icon: const Icon(Icons.person_outline),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        label: const Text('Vào với tư cách Khách'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({
    required this.isGuest,
    this.memberId = 1,
    this.memberName = 'Hội viên',
    this.memberEmail = '',
    this.memberQr = '',
    this.isNewMember = false,
    this.assignedTrainerId = 0,
    super.key,
  });

  final bool isGuest;
  final int memberId;
  final String memberName;
  final String memberEmail;
  final String memberQr;
  final bool isNewMember;
  final int assignedTrainerId;

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  final GymApiService _api = GymApiService();
  final TextEditingController _checkInQrController = TextEditingController();
  String _checkInResult = '';
  Timer? _contentTimer;
  bool _isSyncing = false;
  DateTime? _lastSyncAt;
  String _selectedPage = 'Tổng quan';
  bool get _isGuest => widget.isGuest;
  bool _promotionUsed = false;

  List<Map<String, dynamic>> _apiSessions = [];
  List<Map<String, dynamic>> _workouts = [];
  List<Map<String, dynamic>> _bodyMetrics = [];
  List<Map<String, dynamic>> _personalBookings = [];

  String? _selectedSubjectFilter = 'Tất cả';
  String? _selectedTrainerFilter = 'Tất cả';

  List<String> get _subjectOptions => ['Tất cả', 'Yoga', 'Gym'];
  List<String> get _trainerOptions => [
        'Tất cả',
        ..._trainers.map((t) => t['name'].toString()).toSet(),
      ];

  final List<String> _branches = ['Chi nhánh Quận 1', 'Chi nhánh Thủ Đức'];
  final List<String> _packages = [
    'Gói Gym tháng',
    'Gói Yoga 12 buổi',
    'Gói All-in-One',
  ];
  final List<String> _promotions = ['Giảm 15% gói Yoga tháng đầu'];
  final List<Map<String, dynamic>> _members = [];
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
  final List<Map<String, dynamic>> _managementClasses = [];
  final List<Map<String, dynamic>> _trainers = [
    {
      'id': 1,
      'name': 'HLV Minh Anh',
      'specialty': 'Yoga, Power Yoga',
      'branch': 'Chi nhánh Quận 1',
      'experience': '5 năm kinh nghiệm',
      'description': 'Huấn luyện kỹ thuật thở, thăng bằng và linh hoạt cơ thể.',
    },
    {
      'id': 2,
      'name': 'HLV Quốc Bảo',
      'specialty': 'Gym, Tăng sức mạnh',
      'branch': 'Chi nhánh Thủ Đức',
      'experience': '7 năm kinh nghiệm',
      'description': 'Thiết kế lịch tập giảm mỡ và tăng cơ cá nhân.',
    },
  ];
  final List<Map<String, dynamic>> _trainerReviews = [];
  final List<Map<String, dynamic>> _sessions = [
    {
      'id': '1',
      'time': '06:30',
      'date': '27/12/2026',
      'title': 'Yoga buổi sáng',
      'trainer': 'HLV Minh Anh',
      'branch': 'Chi nhánh Quận 1',
      'slots': '12/15',
      'capacity': '15',
      'booked': '12',
      'waitlist': '0',
      'color': '0xFF0EA5E9',
    },
    {
      'id': '2',
      'time': '09:00',
      'date': '27/12/2026',
      'title': 'Gym tăng sức mạnh',
      'trainer': 'HLV Quốc Bảo',
      'branch': 'Chi nhánh Thủ Đức',
      'slots': '8/10',
      'capacity': '10',
      'booked': '8',
      'waitlist': '0',
      'color': '0xFFF97316',
    },
  ];

  static const _menuItems = [
    {'title': 'Tổng quan', 'icon': Icons.dashboard_outlined},
    {'title': 'Lịch trình', 'icon': Icons.calendar_month_outlined},
    {'title': 'Đăng ký lịch tập', 'icon': Icons.add_task_outlined},
    {'title': 'Lịch sử đặt chỗ', 'icon': Icons.history},
    {'title': 'Chi nhánh', 'icon': Icons.location_on_outlined},
    {'title': 'Cơ sở vật chất', 'icon': Icons.meeting_room_outlined},
    {'title': 'Gói tập', 'icon': Icons.fitness_center_outlined},
    {'title': 'Huấn luyện viên', 'icon': Icons.sports_gymnastics},
    {'title': 'Lịch lớp quản trị', 'icon': Icons.calendar_view_week},
    {'title': 'Nhật ký tập luyện', 'icon': Icons.assignment_outlined},
    {'title': 'Chỉ số cơ thể', 'icon': Icons.monitor_weight_outlined},
    {'title': 'Ưu đãi hội viên mới', 'icon': Icons.card_giftcard_outlined},
    {'title': 'Mã QR của tôi', 'icon': Icons.qr_code_2},
  ];

  List<Map<String, dynamic>> get _visibleMenuItems {
    if (!_isGuest) return _menuItems;
    return _menuItems.where((item) {
      final title = item['title'] as String;
      return title != 'Lịch trình' &&
          title != 'Đăng ký lịch tập' &&
          title != 'Lịch sử đặt chỗ' &&
          title != 'Lịch lớp quản trị' &&
          title != 'Mã QR của tôi' &&
          title != 'Nhật ký tập luyện' &&
          title != 'Chỉ số cơ thể' &&
          title != 'Ưu đãi hội viên mới';
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredSessions {
    return _sessions.where((s) {
      final title = s['title'] ?? '';
      final trainer = s['trainer'] ?? '';
      final matchSubject = _selectedSubjectFilter == null ||
          _selectedSubjectFilter == 'Tất cả' ||
          title.toLowerCase().contains(_selectedSubjectFilter!.toLowerCase());
      final matchTrainer = _selectedTrainerFilter == null ||
          _selectedTrainerFilter == 'Tất cả' ||
          trainer == _selectedTrainerFilter;
      return matchSubject && matchTrainer;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadPromotionStatus();
    _syncAll(showSnack: false);
    // Đồng bộ 2 chiều với Backend/Admin mỗi 6 giây
    _contentTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && !_isSyncing) {
        _syncAll(showSnack: false);
      }
    });
  }

  @override
  void dispose() {
    _contentTimer?.cancel();
    _checkInQrController.dispose();
    _api.dispose();
    super.dispose();
  }

  Future<void> _syncAll({bool showSnack = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      await Future.wait([
        _loadPublicContent(),
        _loadTrainers(),
        _loadManagement(),
        _loadSessions(),
        if (!_isGuest) _loadPersonalData(),
      ]);
      if (!mounted) return;
      setState(() => _lastSyncAt = DateTime.now());
      if (showSnack) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đồng bộ dữ liệu mới nhất')),
        );
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _loadPersonalData() async {
    final results = await Future.wait([
      _api.getWorkouts(memberId: widget.memberId),
      _api.getBodyMetrics(memberId: widget.memberId),
      _api.getPersonalBookings(memberId: widget.memberId),
    ]);
    if (!mounted) return;

    final workoutRes = results[0];
    final metricRes = results[1];
    final bookingRes = results[2];

    setState(() {
      if (workoutRes.isOk &&
          workoutRes.data is Map &&
          (workoutRes.data as Map)['workouts'] is List) {
        _workouts = ((workoutRes.data as Map)['workouts'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }
      if (metricRes.isOk &&
          metricRes.data is Map &&
          (metricRes.data as Map)['metrics'] is List) {
        _bodyMetrics = ((metricRes.data as Map)['metrics'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }
      if (bookingRes.isOk &&
          bookingRes.data is Map &&
          (bookingRes.data as Map)['bookings'] is List) {
        _personalBookings = ((bookingRes.data as Map)['bookings'] as List)
            .whereType<Map<String, dynamic>>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }
    });
  }

  Future<void> _loadManagement() async {
    final response = await _api.getManagement();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final management = (response.data as Map)['management'];
    if (management is! Map || management['classes'] is! List) return;
    setState(() {
      _managementClasses
        ..clear()
        ..addAll(
          (management['classes'] as List)
              .whereType<Map<String, dynamic>>()
              .map((e) => e.map((k, v) => MapEntry(k.toString(), v))),
        );
    });
  }

  Future<void> _loadSessions() async {
    final now = DateTime.now();
    final from =
        now.subtract(const Duration(days: 7)).toIso8601String().substring(0, 10);
    final to =
        now.add(const Duration(days: 30)).toIso8601String().substring(0, 10);
    final response = await _api.getSessions(from: from, to: to);
    if (!mounted || !response.isOk || response.data is! Map) return;
    final sessions = (response.data as Map)['sessions'];
    if (sessions is! List) return;
    setState(() {
      _apiSessions = sessions
          .whereType<Map<String, dynamic>>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    });
  }

  Future<void> _loadTrainers() async {
    final response = await _api.getTrainers();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final data = response.data as Map;
    setState(() {
      if (data['trainers'] is List) {
        _trainers
          ..clear()
          ..addAll(
            (data['trainers'] as List)
                .whereType<Map<String, dynamic>>()
                .map((e) => e.map((k, v) => MapEntry(k.toString(), v))),
          );
      }
      if (data['reviews'] is List) {
        _trainerReviews
          ..clear()
          ..addAll(
            (data['reviews'] as List)
                .whereType<Map<String, dynamic>>()
                .map((e) => e.map((k, v) => MapEntry(k.toString(), v))),
          );
      }
    });
  }

  Future<void> _loadPublicContent() async {
    final response = await _api.getPublicContent();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final content = (response.data as Map)['content'];
    if (content is! Map) return;

    setState(() {
      _replaceStrings(_branches, content['branches']);
      _replaceStrings(_packages, content['packages']);
      _replaceStrings(_promotions, content['promotions']);
      if (content['facilities'] is List) {
        _facilities
          ..clear()
          ..addAll(
            (content['facilities'] as List).whereType<Map<String, dynamic>>().map(
                  (e) => e.map(
                    (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
                  ),
                ),
          );
      }
      if (content['members'] is List) {
        _members
          ..clear()
          ..addAll(
            (content['members'] as List).whereType<Map<String, dynamic>>().map(
                  (e) => e.map(
                    (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
                  ),
                ),
          );
      }
    });
  }

  void _replaceStrings(List<String> target, dynamic values) {
    if (values is! List) return;
    target
      ..clear()
      ..addAll(values.whereType<String>());
  }

  String get _promotionKey {
    final memberId =
        widget.memberQr.isNotEmpty ? widget.memberQr : widget.memberEmail;
    return 'promotion_used_${memberId.isEmpty ? 'guest' : memberId}';
  }

  Future<void> _loadPromotionStatus() async {
    if (_isGuest) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _promotionUsed = prefs.getBool(_promotionKey) ?? false);
  }

  Future<void> _bookSession(Map<String, dynamic> session) async {
    if (_isGuest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập hội viên để đặt chỗ')),
      );
      return;
    }

    final response = await _api.createBooking(
      buoiHocId: int.tryParse(session['id']!) ?? 1,
      hoiVienId: widget.memberId,
    );
    if (!mounted) return;

    var message = response.isOk ? 'Đã đặt chỗ thành công' : '';
    if (response.isOk && response.data is Map) {
      final data = response.data as Map;
      final booking = data['data'] is Map ? data['data'] as Map : data;
      final status =
          booking['trang_thai']?.toString() ?? booking['status']?.toString();
      if (status == 'CHO') {
        message = 'Lớp đã đầy. Bạn đã vào danh sách chờ (CHO).';
      } else if ((data['message']?.toString() ?? '').isNotEmpty) {
        message = data['message'].toString();
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            response.isOk ? const Color(0xFF059669) : const Color(0xFFDC2626),
        content: Text(
          response.isOk ? message : (response.error ?? 'Không thể đặt chỗ'),
        ),
      ),
    );

    if (response.isOk) {
      await Future.wait([_loadSessions(), _loadPersonalData()]);
    }
  }

  Future<void> _cancelBooking(Map<String, dynamic> booking) async {
    final bookingId = int.tryParse('${booking['id'] ?? 0}') ?? 0;
    if (bookingId <= 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận hủy lịch'),
        content: Text(
          'Hủy phiếu đặt chỗ #$bookingId? App Admin sẽ cập nhật ngay sau khi hủy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Giữ lại'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hủy lịch'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final res = await _api.cancelBooking(bookingId);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            res.isOk ? const Color(0xFF059669) : const Color(0xFFDC2626),
        content: Text(
          res.isOk
              ? 'Đã hủy phiếu #$bookingId trên máy chủ'
              : (res.error ?? 'Hủy lịch thất bại'),
        ),
      ),
    );

    if (res.isOk) {
      await Future.wait([_loadSessions(), _loadPersonalData()]);
    }
  }

  String _syncSubtitle() {
    final t = _lastSyncAt;
    if (t == null) return 'Đang đồng bộ...';
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final ss = t.second.toString().padLeft(2, '0');
    return 'HV #${widget.memberId} • Sync $hh:$mm:$ss';
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/promotion_banner.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomLeft,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xE00F172A), Color(0x550F172A)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFF0284C7),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isGuest ? 'Khách' : widget.memberName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      _isGuest
                          ? 'Chế độ xem không cần đăng nhập'
                          : widget.memberEmail,
                      style: const TextStyle(color: Color(0xFFE2E8F0)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final item in _visibleMenuItems)
                    ListTile(
                      leading: Icon(item['icon'] as IconData),
                      title: Text(item['title'] as String),
                      selected: _selectedPage == item['title'],
                      selectedTileColor: const Color(0xFFE0F2FE),
                      selectedColor: const Color(0xFF0284C7),
                      onTap: () {
                        Navigator.of(context).pop();
                        setState(() => _selectedPage = item['title'] as String);
                      },
                    ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Color(0xFFDC2626)),
                    title: const Text(
                      'Đăng xuất',
                      style: TextStyle(color: Color(0xFFDC2626)),
                    ),
                    onTap: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const ClientLoginScreen()),
                      (route) => false,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingHistoryPage() {
    return RefreshIndicator(
      onRefresh: () => _syncAll(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Lịch sử đặt chỗ',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_personalBookings.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chưa có lịch đặt chỗ'),
              ),
            ),
          for (final booking in _personalBookings) ...[
            Builder(builder: (context) {
              final status = booking['trang_thai']?.toString() ?? '';
              final canCancel = status == 'DA_DAT' || status == 'CHO';
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE0F2FE),
                    child: Icon(Icons.event_available, color: Color(0xFF0284C7)),
                  ),
                  title: Text('Buổi học #${booking['buoi_hoc_id']}'),
                  subtitle: Text('Trạng thái: $status'),
                  trailing: canCancel
                      ? IconButton(
                          tooltip: 'Hủy lịch',
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Color(0xFFDC2626),
                          ),
                          onPressed: () => _cancelBooking(booking),
                        )
                      : Text(
                          booking['dat_luc']?.toString() ?? '',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildSchedulePage() {
    return RefreshIndicator(
      onRefresh: () => _syncAll(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Lịch trình tập',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_apiSessions.isNotEmpty)
            for (final session in _apiSessions)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE0F2FE),
                    child: Icon(Icons.calendar_month, color: Color(0xFF0284C7)),
                  ),
                  title: Text(session['class_name']?.toString() ?? 'Lớp học'),
                  subtitle: Text(
                    '${session['session_date']} • ${session['start_time']} - ${session['end_time']}\n'
                    'Sức chứa ${session['booked_count']}/${session['capacity']}'
                    ' • Chờ ${session['waitlist_count']}',
                  ),
                  isThreeLine: true,
                ),
              ),
          for (final s in _filteredSessions)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(s['title'] ?? ''),
                subtitle: Text('${s['trainer']} • ${s['branch']} • ${s['slots']}'),
                trailing: _isGuest
                    ? null
                    : FilledButton(
                        onPressed: () => _bookSession(s),
                        child: const Text('Đặt'),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (_selectedPage) {
      case 'Lịch trình':
      case 'Đăng ký lịch tập':
        return _buildSchedulePage();
      case 'Lịch sử đặt chỗ':
        return _buildBookingHistoryPage();
      default:
        return RefreshIndicator(
          onRefresh: () => _syncAll(showSnack: true),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 16 / 7,
                  child: Image.asset(
                    'assets/promotion_banner.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Xin chào, ${_isGuest ? 'Khách' : widget.memberName}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Chi nhánh: ${_branches.length} • Gói tập: ${_packages.length}'
                ' • Lớp live: ${_apiSessions.length}',
                style: const TextStyle(color: Color(0xFF475569)),
              ),
              const SizedBox(height: 16),
              if (!_isGuest)
                FilledButton.icon(
                  onPressed: () => setState(() => _selectedPage = 'Lịch sử đặt chỗ'),
                  icon: const Icon(Icons.history),
                  label: Text('Xem & hủy lịch đặt (${_personalBookings.length})'),
                ),
            ],
          ),
        );
    }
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
            Text(
              _syncSubtitle(),
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Đồng bộ ngay',
            onPressed: () => _syncAll(showSnack: true),
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: _buildPage(),
    );
  }
}
