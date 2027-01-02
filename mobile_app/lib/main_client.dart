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
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is! Map) return null;
    return value.map((k, v) => MapEntry(k.toString(), v));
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

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final api = GymApiService();
    final response = await api.register(
      email: result['email']!,
      password: result['password']!,
      fullName: result['name']!,
      phoneNumber: result['phone'],
    );
    api.dispose();
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (!response.isOk) {
      setState(() {
        _error = response.error ?? 'Không thể đăng ký tài khoản hội viên.';
      });
      return;
    }

    final data = _asStringMap(response.data);
    final payload = _asStringMap(data?['data']) ?? data;
    final user = _asStringMap(payload?['user']) ?? payload;

    final memberId =
        int.tryParse('${user?['id'] ?? user?['hoi_vien_id'] ?? 0}') ?? 0;
    final qr = (user?['qrCode'] ??
            user?['ma_qr'] ??
            'GYM-MEMBER-${DateTime.now().millisecondsSinceEpoch}')
        .toString();
    final assignedTrainerId =
        int.tryParse('${user?['assignedTrainerId'] ?? 0}') ?? 0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('new_member_${result['email']}', true);
    await prefs.setBool('promotion_used_$qr', false);

    _openDashboard(
      isGuest: false,
      memberId: memberId,
      memberName: (user?['fullName'] ?? user?['ho_ten'] ?? result['name'])
          .toString(),
      memberEmail: result['email']!,
      memberQr: qr,
      isNewMember: true,
      assignedTrainerId: assignedTrainerId,
    );
  }

  void _openDashboard({
    required bool isGuest,
    int memberId = 0,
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

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final api = GymApiService();
    final response = await api.login(email: email, password: password);
    api.dispose();
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (!response.isOk) {
      setState(() {
        _error = response.error ?? 'Email hoặc mật khẩu không chính xác.';
      });
      return;
    }

    final data = _asStringMap(response.data);
    final user = _asStringMap(data?['user']) ?? _asStringMap(data?['data']);
    final role = user?['role'] ?? user?['vai_tro'];
    if (role != null &&
        role.toString() != 'HOI_VIEN' &&
        role.toString() != 'MEMBER') {
      setState(() => _error = 'Tài khoản này không thuộc app Hội viên.');
      return;
    }

    final memberId =
        int.tryParse('${user?['id'] ?? user?['hoi_vien_id'] ?? 0}') ?? 0;
    final name = (user?['fullName'] ?? user?['ho_ten'] ?? 'Hội viên').toString();
    final qr = (user?['qrCode'] ?? user?['ma_qr'] ?? '').toString();
    final assignedTrainerId =
        int.tryParse('${user?['assignedTrainerId'] ?? 0}') ?? 0;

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
                        onPressed: _isSubmitting ? null : _loginMember,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(
                          _isSubmitting ? 'Đang đăng nhập...' : 'Đăng nhập Hội viên',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isSubmitting ? null : _showRegisterMemberForm,
                        icon: const Icon(Icons.person_add_alt),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        label: const Text('Đăng ký tài khoản hội viên mới'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _openDashboard(isGuest: true),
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
    this.memberId = 0,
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
  Timer? _contentTimer;
  bool _isSyncing = false;
  String? _syncError;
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
        ..._trainers.map((t) => (t['name'] ?? '').toString()).where((s) => s.isNotEmpty).toSet(),
      ];

  final List<String> _branches = [];
  final List<String> _packages = [];
  final List<String> _promotions = [];
  final List<Map<String, dynamic>> _members = [];
  final List<Map<String, dynamic>> _facilities = [];
  final List<Map<String, dynamic>> _managementClasses = [];
  final List<Map<String, dynamic>> _trainers = [];
  final List<Map<String, dynamic>> _trainerReviews = [];
  final List<Map<String, dynamic>> _sessions = [];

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
    final source = _apiSessions.isNotEmpty ? _apiSessions : _sessions;
    return source.where((s) {
      final title = (s['title'] ?? s['class_name'] ?? '').toString();
      final trainer = (s['trainer'] ?? s['trainer_name'] ?? '').toString();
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
    _contentTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && !_isSyncing) {
        _syncAll(showSnack: false);
      }
    });
  }

  @override
  void dispose() {
    _contentTimer?.cancel();
    _api.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _extractMapList(dynamic raw, List<String> keys) {
    dynamic target = raw;
    if (target is Map) {
      for (final key in keys) {
        if (target is Map && target.containsKey(key)) {
          target = target[key];
          break;
        }
      }
    }
    if (target is! List) return const [];
    return target
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  List<String> _extractStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((item) {
          if (item is Map) {
            return (item['name'] ?? item['title'] ?? '').toString().trim();
          }
          return item.toString().trim();
        })
        .where((s) => s.isNotEmpty)
        .toList();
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
        if (!_isGuest && widget.memberId > 0) _loadPersonalData(),
      ]);
      if (!mounted) return;
      setState(() => _lastSyncAt = DateTime.now());
      if (showSnack) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _syncError ?? 'Đã đồng bộ dữ liệu từ máy chủ',
            ),
          ),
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
      if (workoutRes.isOk) {
        _workouts = _extractMapList(workoutRes.data, ['workouts', 'data']);
      }
      if (metricRes.isOk) {
        _bodyMetrics = _extractMapList(metricRes.data, ['metrics', 'data']);
      }
      if (bookingRes.isOk) {
        _personalBookings = _extractMapList(bookingRes.data, ['bookings', 'data']);
      }
    });
  }

  Future<void> _loadManagement() async {
    final response = await _api.getManagement();
    if (!mounted) return;
    if (!response.isOk) {
      _syncError = response.error ?? 'Không tải được dữ liệu quản trị.';
      return;
    }
    final data = response.data;
    final management = data is Map && data['management'] is Map
        ? data['management'] as Map
        : data;
    final classes = _extractMapList(management, ['classes', 'data']);
    setState(() {
      _syncError = null;
      _managementClasses
        ..clear()
        ..addAll(classes);
    });
  }

  Future<void> _loadSessions() async {
    final now = DateTime.now();
    final from =
        now.subtract(const Duration(days: 7)).toIso8601String().substring(0, 10);
    final to =
        now.add(const Duration(days: 30)).toIso8601String().substring(0, 10);
    final response = await _api.getSessions(from: from, to: to);
    if (!mounted) return;
    if (!response.isOk) {
      _syncError = response.error ?? 'Không tải được lịch buổi học.';
      return;
    }
    final parsed = _extractMapList(response.data, ['sessions', 'data']);
    setState(() {
      _syncError = null;
      _apiSessions = parsed;
      _sessions
        ..clear()
        ..addAll(parsed);
    });
  }

  Future<void> _loadTrainers() async {
    final response = await _api.getTrainers();
    if (!mounted) return;
    if (!response.isOk) {
      _syncError = response.error ?? 'Không tải được danh sách HLV.';
      return;
    }
    final trainers = _extractMapList(response.data, ['trainers', 'data']);
    final reviews = _extractMapList(response.data, ['reviews']);
    setState(() {
      _syncError = null;
      _trainers
        ..clear()
        ..addAll(trainers);
      _trainerReviews
        ..clear()
        ..addAll(reviews);
    });
  }

  Future<void> _loadPublicContent() async {
    final response = await _api.getPublicContent();
    if (!mounted) return;
    if (!response.isOk) {
      _syncError = response.error ?? 'Không tải được nội dung công khai.';
      return;
    }
    final data = response.data;
    final content = data is Map && data['content'] is Map
        ? data['content'] as Map
        : data;
    if (content is! Map) return;

    setState(() {
      _syncError = null;
      _branches
        ..clear()
        ..addAll(_extractStringList(content['branches']));
      _packages
        ..clear()
        ..addAll(_extractStringList(content['packages']));
      _promotions
        ..clear()
        ..addAll(_extractStringList(content['promotions']));
      _facilities
        ..clear()
        ..addAll(_extractMapList(content['facilities'], ['facilities', 'data']));
      _members
        ..clear()
        ..addAll(_extractMapList(content['members'], ['members', 'data']));
    });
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

    final sessionId =
        int.tryParse('${session['id'] ?? session['buoi_hoc_id'] ?? 0}') ?? 0;
    if (sessionId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thiếu mã buổi học hợp lệ từ máy chủ')),
      );
      return;
    }

    final response = await _api.createBooking(
      buoiHocId: sessionId,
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
    if (_syncError != null) return 'Lỗi đồng bộ: $_syncError';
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
                child: Text('Chưa có lịch đặt chỗ từ hệ thống'),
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
    final sessions = _filteredSessions;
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
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedSubjectFilter,
                  decoration: const InputDecoration(
                    labelText: 'Bộ môn',
                    border: OutlineInputBorder(),
                  ),
                  items: _subjectOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedSubjectFilter = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedTrainerFilter,
                  decoration: const InputDecoration(
                    labelText: 'HLV',
                    border: OutlineInputBorder(),
                  ),
                  items: _trainerOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedTrainerFilter = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chưa có buổi học nào được Admin đồng bộ'),
              ),
            ),
          for (final s in sessions)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F2FE),
                  child: Icon(Icons.calendar_month, color: Color(0xFF0284C7)),
                ),
                title: Text(
                  (s['class_name'] ?? s['title'] ?? 'Lớp học').toString(),
                ),
                subtitle: Text(
                  '${s['session_date'] ?? s['date'] ?? ''} • '
                  '${s['start_time'] ?? s['time'] ?? ''}'
                  '${s['end_time'] != null ? ' - ${s['end_time']}' : ''}\n'
                  'HLV: ${s['trainer'] ?? s['trainer_name'] ?? '-'} • '
                  'Sức chứa: ${s['booked_count'] ?? s['booked'] ?? 0}/${s['capacity'] ?? 0}',
                ),
                isThreeLine: true,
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

  Widget _buildListSection({
    required String title,
    required List<String> items,
    required String emptyText,
    required IconData icon,
  }) {
    return RefreshIndicator(
      onRefresh: () => _syncAll(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(emptyText),
              ),
            ),
          for (final item in items)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(icon, color: const Color(0xFF0284C7)),
                title: Text(item),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapListSection({
    required String title,
    required List<Map<String, dynamic>> items,
    required String emptyText,
    required String Function(Map<String, dynamic>) titleBuilder,
    required String Function(Map<String, dynamic>) subtitleBuilder,
    required IconData icon,
  }) {
    return RefreshIndicator(
      onRefresh: () => _syncAll(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(emptyText),
              ),
            ),
          for (final item in items)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(icon, color: const Color(0xFF0284C7)),
                title: Text(titleBuilder(item)),
                subtitle: Text(subtitleBuilder(item)),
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
      case 'Chi nhánh':
        return _buildListSection(
          title: 'Chi nhánh',
          items: _branches,
          emptyText: 'Chưa có chi nhánh từ Admin',
          icon: Icons.location_on_outlined,
        );
      case 'Gói tập':
        return _buildListSection(
          title: 'Gói tập',
          items: _packages,
          emptyText: 'Chưa có gói tập từ Admin',
          icon: Icons.fitness_center_outlined,
        );
      case 'Ưu đãi hội viên mới':
        return _buildListSection(
          title: 'Ưu đãi hội viên mới',
          items: _promotions,
          emptyText: _promotionUsed
              ? 'Bạn đã sử dụng ưu đãi hội viên mới'
              : 'Chưa có ưu đãi từ Admin',
          icon: Icons.card_giftcard_outlined,
        );
      case 'Cơ sở vật chất':
        return _buildMapListSection(
          title: 'Cơ sở vật chất',
          items: _facilities,
          emptyText: 'Chưa có cơ sở vật chất từ Admin',
          titleBuilder: (f) => (f['name'] ?? 'Cơ sở').toString(),
          subtitleBuilder: (f) =>
              '${f['address'] ?? ''} • ${f['condition'] ?? ''}',
          icon: Icons.meeting_room_outlined,
        );
      case 'Huấn luyện viên':
        return _buildMapListSection(
          title: 'Huấn luyện viên',
          items: _trainers,
          emptyText: 'Chưa có HLV từ Admin',
          titleBuilder: (t) => (t['name'] ?? 'HLV').toString(),
          subtitleBuilder: (t) =>
              '${t['specialty'] ?? ''} • ${t['branch'] ?? ''}',
          icon: Icons.sports_gymnastics,
        );
      case 'Lịch lớp quản trị':
        return _buildMapListSection(
          title: 'Lịch lớp quản trị',
          items: _managementClasses,
          emptyText: 'Chưa có lớp quản trị từ Admin',
          titleBuilder: (c) => (c['name'] ?? c['title'] ?? 'Lớp').toString(),
          subtitleBuilder: (c) =>
              '${c['schedule'] ?? ''} • ${c['branch'] ?? ''}',
          icon: Icons.calendar_view_week,
        );
      case 'Nhật ký tập luyện':
        return _buildMapListSection(
          title: 'Nhật ký tập luyện',
          items: _workouts,
          emptyText: 'Chưa có nhật ký tập luyện',
          titleBuilder: (w) => (w['title'] ?? w['name'] ?? 'Buổi tập').toString(),
          subtitleBuilder: (w) => (w['date'] ?? w['note'] ?? '').toString(),
          icon: Icons.assignment_outlined,
        );
      case 'Chỉ số cơ thể':
        return _buildMapListSection(
          title: 'Chỉ số cơ thể',
          items: _bodyMetrics,
          emptyText: 'Chưa có chỉ số cơ thể',
          titleBuilder: (m) => 'Cân nặng: ${m['weight'] ?? '-'} kg',
          subtitleBuilder: (m) => (m['recorded_at'] ?? m['date'] ?? '').toString(),
          icon: Icons.monitor_weight_outlined,
        );
      case 'Mã QR của tôi':
        return Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.qr_code_2, size: 120, color: Color(0xFF0F172A)),
                  const SizedBox(height: 12),
                  Text(
                    widget.memberName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.memberQr.isNotEmpty
                        ? widget.memberQr
                        : 'Chưa có mã QR từ hệ thống',
                  ),
                ],
              ),
            ),
          ),
        );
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
                ' • HLV: ${_trainers.length} • Lớp live: ${_apiSessions.length}',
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