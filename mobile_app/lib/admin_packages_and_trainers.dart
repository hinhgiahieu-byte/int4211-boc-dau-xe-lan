import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
      setState(
        () => _error = 'Chỉ tài khoản quản trị mới được đăng nhập ứng dụng này.',
      );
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

    final result = await showModalBottomSheet?>(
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

Future?> showMemberFormSheet(
  BuildContext context, {
  Map<String, dynamic>? existing,
  required List<String> branches,
}) {
  final baseBranches = branches.isEmpty
      ? <String>['Chi nhánh Quận 1', 'Chi nhánh Thủ Đức']
      : branches.take(2).toList();
  final branchItems = <String>[
    ...baseBranches,
    if (!baseBranches.contains('Đa chi nhánh')) 'Đa chi nhánh',
  ];

  final nameCtrl = TextEditingController(
    text: existing?['name']?.toString() ??
        existing?['full_name']?.toString() ??
        '',
  );
  final ageCtrl = TextEditingController(
    text: existing?['age']?.toString() ??
        existing?['tuoi']?.toString() ??
        '',
  );
  final phoneCtrl = TextEditingController(
    text: existing?['phone']?.toString() ??
        existing?['sdt']?.toString() ??
        existing?['code']?.toString() ??
        '',
  );
  final addressCtrl = TextEditingController(
    text: existing?['address']?.toString() ??
        existing?['dia_chi']?.toString() ??
        '',
  );
  final bioCtrl = TextEditingController(
    text: existing?['bio']?.toString() ??
        existing?['ly_lich']?.toString() ??
        existing?['assessment']?.toString() ??
        '',
  );

  String selectedBranch =
      existing?['branch']?.toString() ?? branchItems.first;
  if (!branchItems.contains(selectedBranch)) {
    selectedBranch = branchItems.first;
  }

  bool isNewMember =
      existing?['isNew'] == true || existing?['is_new'] == true;

  return showModalBottomSheet?>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;

          return Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Thêm hội viên' : 'Chỉnh sửa hội viên',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Họ và tên',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Tuổi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 7,
                        child: TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại / Email',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBranch,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Chi nhánh',
                      border: OutlineInputBorder(),
                    ),
                    items: branchItems
                        .map(
                          (b) => DropdownMenuItem<String>(
                            value: b,
                            child: Text(
                              b,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setModalState(() => selectedBranch = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Địa chỉ nơi ở',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bioCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Thông tin lý lịch',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hội viên mới'),
                    value: isNewMember,
                    onChanged: (v) => setModalState(() => isNewMember = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(ctx, {
                          ...(existing ?? <String, dynamic>{}),
                          'id': existing?['id'] ??
                              DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                          'name': nameCtrl.text.trim(),
                          'age': int.tryParse(ageCtrl.text.trim()) ??
                              ageCtrl.text.trim(),
                          'phone': phoneCtrl.text.trim(),
                          'address': addressCtrl.text.trim(),
                          'bio': bioCtrl.text.trim(),
                          'branch': selectedBranch,
                          'isNew': isNewMember,
                        });
                      },
                      child: const Text('Lưu thay đổi'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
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
  String _revenueFilter = 'Tất cả';
  String _selectedLogMemberCode = 'hoivien1@gymyoga.vn';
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
    '06:00 - Yoga buổi sáng (T2/T4/T6) • HLV Minh Anh • Chi nhánh Quận 1',
    '18:30 - Gym cá nhân (T3/T5/T7) • HLV Quốc Bảo • Chi nhánh Thủ Đức',
  ];
  final List> _members = [
    {
      'id': 'm1',
      'name': 'Huỳnh Ngọc Lâm',
      'code': 'hoivien1@gymyoga.vn',
      'phone': 'hoivien1@gymyoga.vn',
      'branch': 'Chi nhánh Quận 1',
      'status': 'HOI_VIEN',
      'height': '175 cm',
      'weight': '72.5 kg',
      'body_fat': '18%',
      'assessment': 'Tăng cơ tốt • Cần chú ý hạn chế nước ngọt',
    },
    {
      'id': 'm2',
      'name': 'Lương Văn Đô',
      'code': 'hoivien2@gymyoga.vn',
      'phone': 'hoivien2@gymyoga.vn',
      'branch': 'Chi nhánh Thủ Đức',
      'status': 'HOI_VIEN',
      'height': '168 cm',
      'weight': '58.2 kg',
      'body_fat': '22%',
      'assessment': 'Thể trạng linh hoạt • Nên tăng sức bền yoga',
    },
    {
      'id': 'm3',
      'name': 'Trần Nguyễn Đức Anh',
      'code': 'hoivien3@gymyoga.vn',
      'phone': 'hoivien3@gymyoga.vn',
      'branch': 'Chi nhánh Quận 1',
      'status': 'HOI_VIEN',
      'height': '172 cm',
      'weight': '61.8 kg',
      'body_fat': '20%',
      'assessment': 'Phục hồi tốt • Duy trì lịch tập đều đặn',
    },
  ];
  final List<String> _promotions = [
    'Giảm 15% Gói Yoga 12 buổi (HSD: 31/01/2027)',
  ];

  final List> _facilities = [
    {
      'name': 'Phòng Gym Quận 1',
      'address': '45 Nguyễn Huệ, Bến Nghé, Quận 1, TP.HCM',
      'lat': 10.7758,
      'lng': 106.7038,
      'hours': '05:30 - 22:30',
      'capacity': '85/120 hội viên',
      'condition': 'Hoạt động tốt',
      'equipment_list': [
        {
          'name': 'Máy chạy bộ Technogym',
          'zone': 'Cardio',
          'qty': 12,
          'status': 'Tốt',
        },
        {
          'name': 'Xe đạp Spinning',
          'zone': 'Cardio',
          'qty': 10,
          'status': 'Tốt',
        },
        {
          'name': 'Rack Squat & Olympic Bar',
          'zone': 'Tạ tự do',
          'qty': 6,
          'status': 'Tốt',
        },
        {
          'name': 'Dumbbell (2kg - 45kg)',
          'zone': 'Tạ tự do',
          'qty': 24,
          'status': 'Bảo trì',
        },
        {
          'name': 'Cable Crossover 2 chiều',
          'zone': 'Máy khối',
          'qty': 3,
          'status': 'Tốt',
        },
      ],
    },
    {
      'name': 'Studio Yoga & Cơ sở Thủ Đức',
      'address': '118 Võ Văn Ngân, Linh Chiểu, TP. Thủ Đức, TP.HCM',
      'lat': 10.8497,
      'lng': 106.7634,
      'hours': '06:00 - 21:30',
      'capacity': '32/50 hội viên',
      'condition': 'Đang bảo trì 1 thiết bị',
      'equipment_list': [
        {
          'name': 'Thảm Yoga Manduka Pro',
          'zone': 'Sàn Yoga',
          'qty': 40,
          'status': 'Tốt',
        },
        {
          'name': 'Gạch & dây Yoga',
          'zone': 'Phụ kiện',
          'qty': 60,
          'status': 'Tốt',
        },
        {
          'name': 'Máy Reformer Pilates',
          'zone': 'Pilates',
          'qty': 4,
          'status': 'Bảo trì',
        },
      ],
    },
  ];

  final Map<String, List>> _memberLogs = {
    'hoivien1@gymyoga.vn': [
      {
        'date': '2027-01-02',
        'session': 'Gym thân trên + Cardio nhẹ',
        'weight_kg': 72.2,
        'body_fat_pct': 17.8,
        'waist_cm': 81.0,
        'chest_cm': 99.0,
        'duration_min': 65,
        'rpe': 8,
        'exercises': [
          {'name': 'Bench Press', 'sets': '4x8', 'load': '65 kg'},
          {'name': 'Lat Pulldown', 'sets': '3x12', 'load': '50 kg'},
          {'name': 'Incline Walk', 'sets': '20 phút', 'load': '5.2 km/h'},
        ],
      },
      {
        'date': '2026-12-30',
        'session': 'Leg Day & Core',
        'weight_kg': 72.5,
        'body_fat_pct': 18.0,
        'waist_cm': 81.5,
        'chest_cm': 98.5,
        'duration_min': 75,
        'rpe': 9,
        'exercises': [
          {'name': 'Barbell Squat', 'sets': '4x6', 'load': '90 kg'},
          {'name': 'Romanian Deadlift', 'sets': '3x10', 'load': '75 kg'},
        ],
      },
    ],
  };

  late final List> _trainers = _defaultTrainers();

  List> _defaultTrainers() {
    final now = DateTime.now();
    return [
      {
        'id': 1,
        'name': 'HLV Minh Anh',
        'phone': '0909 112 233',
        'specialty': 'Yoga, Power Yoga',
        'branch': 'Chi nhánh Quận 1',
        'shift': 'Sáng (06:00 - 14:00)',
        'experience': '5 năm kinh nghiệm',
        'active_clients': 14,
        'rating': 4.9,
        'status': 'Đang hoạt động',
        'license_name': 'Yoga Alliance RYT-200 & CPR',
        'license_code': 'RYT-2024-8821',
        'license_issuer': 'Yoga Alliance',
        'license_expiry': now.add(const Duration(days: 14)).toIso8601String(),
        'health_facility': 'BV Đa khoa Tâm Anh',
        'health_check_date':
            now.subtract(const Duration(days: 180)).toIso8601String(),
        'health_check_expiry':
            now.add(const Duration(days: 185)).toIso8601String(),
        'description':
            'Huấn luyện kỹ thuật thở, thăng bằng và linh hoạt cơ thể.',
      },
      {
        'id': 2,
        'name': 'HLV Quốc Bảo',
        'phone': '0918 554 433',
        'specialty': 'Gym, Tăng sức mạnh',
        'branch': 'Chi nhánh Thủ Đức',
        'shift': 'Chiều (13:30 - 21:30)',
        'experience': '7 năm kinh nghiệm',
        'active_clients': 19,
        'rating': 4.8,
        'status': 'Đang hoạt động',
        'license_name': 'Chứng chỉ HLV Thể hình Quốc gia (Bậc 2)',
        'license_code': 'HLV-QG-2024-4410',
        'license_issuer': 'Liên đoàn Cử tạ - Thể hình VN',
        'license_expiry': now.add(const Duration(days: 240)).toIso8601String(),
        'health_facility': 'BV Đa khoa Khu vực Thủ Đức',
        'health_check_date':
            now.subtract(const Duration(days: 355)).toIso8601String(),
        'health_check_expiry':
            now.add(const Duration(days: 10)).toIso8601String(),
        'description':
            'Thiết kế lịch tập giảm mỡ, tăng cơ và phục hồi chấn thương.',
      },
    ];
  }

  final List> _revenueTransactions = [
    {
      'code': 'HD-2027-01',
      'member': 'Huỳnh Ngọc Lâm',
      'package': 'Gói All-in-One (3 tháng)',
      'branch': 'Chi nhánh Quận 1',
      'amount': 6500000,
      'method': 'Chuyển khoản',
      'date': '02/01/2027',
      'status': 'Đã thanh toán',
    },
    {
      'code': 'HD-2027-02',
      'member': 'Lương Văn Đô',
      'package': 'Gói Yoga 12 buổi',
      'branch': 'Chi nhánh Thủ Đức',
      'amount': 2400000,
      'method': 'Ví điện tử',
      'date': '01/01/2027',
      'status': 'Đã thanh toán',
    },
    {
      'code': 'HD-2027-03',
      'member': 'Trần Nguyễn Đức Anh',
      'package': 'Gói Gym tháng',
      'branch': 'Chi nhánh Quận 1',
      'amount': 850000,
      'method': 'Tiền mặt',
      'date': '01/01/2027',
      'status': 'Chờ xác nhận',
    },
  ];

  final List> _trainerReviews = [];
  final List> _trainerAssignments = [];
  final List> _managementBranches = [];
  final List> _managementRooms = [];
  final List> _managementPlans = [];
  final List> _managementClasses = [];
  final List> _liveSessions = [];

  String _selectedPage = 'Tổng quan';
  final List> _upcomingBookings = [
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
    {'title': 'Nhật ký & Chỉ số', 'icon': Icons.monitor_heart_outlined},
    {'title': 'Huấn luyện viên', 'icon': Icons.sports_gymnastics},
    {'title': 'Doanh thu', 'icon': Icons.payments_outlined},
    {'title': 'Quản lý vận hành', 'icon': Icons.domain},
    {'title': 'Check-in QR', 'icon': Icons.qr_code_scanner},
    {'title': 'Cảnh báo hội viên', 'icon': Icons.notifications_outlined},
    {'title': 'Báo cáo & thống kê', 'icon': Icons.bar_chart},
  ];

  @override
  void initState() {
    super.initState();
    _syncAllData(showSnack: false);
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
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

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  int? _daysUntil(dynamic isoDate) {
    final dt = _parseDate(isoDate);
    if (dt == null) return null;
    return dt.difference(DateTime.now()).inDays;
  }

  bool _trainerHasWarning(Map<String, dynamic> t) {
    final licDays = _daysUntil(t['license_expiry']);
    final healthDays = _daysUntil(t['health_check_expiry']);
    return (licDays != null && licDays <= 30) ||
        (healthDays != null && healthDays <= 30);
  }

  int get _trainerWarningCount => _trainers.where(_trainerHasWarning).length;

  String _formatVnd(int amount) {
    final raw = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final remain = raw.length - i;
      buf.write(raw[i]);
      if (remain > 1 && remain % 3 == 1) buf.write('.');
    }
    return '${buf.toString()} đ';
  }

  String _formatShortDate(dynamic isoDate) {
    final dt = _parseDate(isoDate);
    if (dt == null) return 'Chưa cập nhật';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _openGoogleMaps(Map<String, dynamic> facility) async {
    final lat = facility['lat'];
    final lng = facility['lng'];
    final address = Uri.encodeComponent('${facility['address'] ?? ''}');
    final Uri uri = (lat != null && lng != null)
        ? Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng')
        : Uri.parse('https://www.google.com/maps/search/?api=1&query=$address');

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được Google Maps trên thiết bị.')),
      );
    }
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
    final List<dynamic> list = raw is List
        ? raw
        : (raw is Map && raw['sessions'] is List
            ? raw['sessions'] as List<dynamic>
            : (raw is Map && raw['data'] is List
                ? raw['data'] as List<dynamic>
                : const <dynamic>[]));

    setState(() {
      _liveSessions
        ..clear()
        ..addAll(
          list.whereType>().map(
                (item) => item.map((k, v) => MapEntry(k.toString(), v)),
              ),
        );
    });
  }

  Future<void> _loadManagement() async {
    final response = await _api.getManagement();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final data = response.data as Map<dynamic, dynamic>;
    final management = data['management'] is Map
        ? data['management'] as Map<dynamic, dynamic>
        : null;
    if (management == null) return;
    setState(() {
      _replaceManagementMaps(_managementBranches, management['branches']);
      _replaceManagementMaps(_managementRooms, management['rooms']);
      _replaceManagementMaps(_managementPlans, management['plans']);
      _replaceManagementMaps(_managementClasses, management['classes']);
    });
  }

  void _replaceManagementMaps(
    List> target,
    dynamic values,
  ) {
    if (values is! List) return;
    target
      ..clear()
      ..addAll(
        values.whereType>().map(
              (item) => item.map((key, value) => MapEntry(key.toString(), value)),
            ),
      );
  }

  Future<void> _loadReportAlerts() async {
    final response = await _api.getMemberAlerts();
    if (!mounted || !response.isOk || response.data is! Map) return;
    setState(() {
      _reportAlerts = (response.data as Map<dynamic, dynamic>).map(
        (key, value) => MapEntry(key.toString(), value),
      );
    });
  }

  Future<void> _loadTrainers() async {
    final response = await _api.getTrainers();
    final assignmentResponse = await _api.getTrainerAssignments();
    if (!mounted || !response.isOk || response.data is! Map) return;
    final data = response.data as Map<dynamic, dynamic>;
    setState(() {
      if (data['trainers'] is List) {
        final serverList = (data['trainers'] as List<dynamic>)
            .whereType>()
            .map((item) => item.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
        if (serverList.isNotEmpty) {
          _trainers
            ..clear()
            ..addAll(serverList);
        }
      }
      if (data['reviews'] is List) {
        _trainerReviews
          ..clear()
          ..addAll(
            (data['reviews'] as List<dynamic>)
                .whereType>()
                .map(
                  (item) => item.map((key, value) => MapEntry(key.toString(), value)),
                ),
          );
      }
      if (assignmentResponse.isOk &&
          assignmentResponse.data is Map &&
          (assignmentResponse.data as Map<dynamic, dynamic>)['assignments']
              is List) {
        _trainerAssignments
          ..clear()
          ..addAll(
            ((assignmentResponse.data as Map<dynamic, dynamic>)['assignments']
                    as List<dynamic>)
                .whereType>()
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

    final content = (response.data as Map<dynamic, dynamic>)['content'];
    if (content is! Map) return;

    setState(() {
      _replaceStrings(_branches, content['branches']);
      _replaceStrings(_packages, content['packages']);
      _replaceStrings(_schedules, content['schedules']);
      _replaceStrings(_promotions, content['promotions']);
      final parsedMembers = _parseMembers(content['members']);
      if (parsedMembers.isNotEmpty) {
        _members
          ..clear()
          ..addAll(parsedMembers);
      }
      final parsedFacilities = _parseFacilities(content['facilities']);
      if (parsedFacilities.isNotEmpty) {
        _facilities
          ..clear()
          ..addAll(parsedFacilities);
      }
    });
  }

  void _replaceStrings(List<String> target, dynamic values) {
    if (values is! List || values.isEmpty) return;
    final parsed = values
        .map((e) => e is Map
            ? (e['name'] ?? e['title'] ?? '').toString()
            : e.toString())
        .where((s) => s.trim().isNotEmpty)
        .toList();
    if (parsed.isEmpty) return;
    target
      ..clear()
      ..addAll(parsed);
  }

  List> _parseFacilities(dynamic values) {
    if (values is! List) return [];
    return values
        .whereType>()
        .map(
          (item) => item.map(
            (key, value) => MapEntry(key.toString(), value),
          ),
        )
        .toList();
  }

  List> _parseMembers(dynamic values) {
    if (values is! List) return [];
    return values
        .whereType>()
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
      facilities: _facilities
          .map((e) => e.map((k, v) => MapEntry(k, v.toString())))
          .toList(),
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
                      trailing: item['title'] == 'Huấn luyện viên' &&
                              _trainerWarningCount > 0
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$_trainerWarningCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : null,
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

  Widget _buildCurrentPage() {
    switch (_selectedPage) {
      case 'Tổng quan':
        return _buildOverview();
      case 'Lịch trình':
        return _buildStringListPage(
          title: 'Lịch trình lớp & ca PT',
          items: _schedules,
          addLabel: 'Xếp lịch mới',
          onAddTap: _showSchedulePickerDialog,
        );
      case 'Cơ sở & Chi nhánh':
        return _buildFacilitiesPage();
      case 'Gói tập':
        return _buildStringListPage(
          title: 'Danh sách gói tập',
          items: _packages,
          addLabel: 'Thêm gói tập',
        );
      case 'Ưu đãi hội viên mới':
        return _buildStringListPage(
          title: 'Ưu đãi & khuyến mãi',
          items: _promotions,
          addLabel: 'Tạo ưu đãi',
          onAddTap: _showPromotionPickerDialog,
        );
      case 'Danh sách hội viên':
        return _buildMembersPage();
      case 'Nhật ký & Chỉ số':
        return _buildMemberLogsPage();
      case 'Huấn luyện viên':
        return _buildTrainersPage();
      case 'Doanh thu':
        return _buildRevenuePage();
      case 'Quản lý vận hành':
        return _buildOperationsPage();
      case 'Check-in QR':
        return _buildCheckInPage();
      case 'Cảnh báo hội viên':
        return _buildAlertsPage();
      case 'Báo cáo & thống kê':
        return _buildReportsPage();
      default:
        return _buildOverview();
    }
  }

  Widget _buildOverview() {
    final paidTotal = _revenueTransactions
        .where((e) => e['status'] == 'Đã thanh toán')
        .fold<int>(0, (sum, e) => sum + ((e['amount'] as int?) ?? 0));

    return RefreshIndicator(
      onRefresh: () => _syncAllData(showSnack: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (_trainerWarningCount > 0)
            Card(
              color: const Color(0xFFFFFBEB),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Color(0xFFF59E0B)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFD97706),
                ),
                title: Text(
                  '$_trainerWarningCount PT có chứng chỉ hoặc giấy khám sức khỏe sắp/đã hết hạn',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: TextButton(
                  onPressed: () =>
                      setState(() => _selectedPage = 'Huấn luyện viên'),
                  child: const Text('Kiểm tra'),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard(
                'Doanh thu đã thu',
                _formatVnd(paidTotal),
                Icons.payments,
                const [Color(0xFF047857), Color(0xFF10B981)],
              ),
              _statCard(
                'Cảnh báo PT',
                '$_trainerWarningCount hồ sơ',
                Icons.health_and_safety,
                const [Color(0xFFB45309), Color(0xFFF59E0B)],
              ),
              _statCard(
                'Buổi học Live',
                '${_liveSessions.length}',
                Icons.event_available,
                const [Color(0xFF0369A1), Color(0xFF38BDF8)],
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
                        leading:
                            const Icon(Icons.sync, color: Color(0xFF0284C7)),
                        title: Text(
                          '${s['ten_lop'] ?? s['name'] ?? 'Buổi học'}',
                        ),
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

  Widget _buildStringListPage({
    required String title,
    required List<String> items,
    required String addLabel,
    VoidCallback? onAddTap,
  }) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            FilledButton.icon(
              onPressed: onAddTap ??
                  () async {
                    final ctrl = TextEditingController();
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(addLabel),
                        content: TextField(controller: ctrl),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Hủy'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Lưu'),
                          ),
                        ],
                      ),
                    );
                    final text = ctrl.text.trim();
                    ctrl.dispose();
                    if (ok == true && text.isNotEmpty) {
                      setState(() => items.add(text));
                      await _savePublicContent();
                    }
                  },
              icon: const Icon(Icons.add),
              label: Text(addLabel),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final item in items)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF0284C7),
              ),
              title: Text(item),
            ),
          ),
      ],
    );
  }

  Future<void> _showSchedulePickerDialog() async {
    String branch = _branches.isNotEmpty ? _branches.first : 'Chi nhánh Quận 1';
    String classType = 'Yoga buổi sáng';
    String trainerName =
        _trainers.isNotEmpty ? '${_trainers.first['name']}' : 'HLV Minh Anh';
    TimeOfDay startTime = const TimeOfDay(hour: 6, minute: 0);
    final days = <String>{'T2', 'T4', 'T6'};

    const classTypes = [
      'Yoga buổi sáng',
      'Power Yoga',
      'Gym tăng sức mạnh',
      'Gym cá nhân (PT)',
      'Pilates phục hồi',
    ];
    const allDays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final hh = startTime.hour.toString().padLeft(2, '0');
          final mm = startTime.minute.toString().padLeft(2, '0');
          final dayText = days.isEmpty ? 'Chưa chọn ngày' : days.join(', ');

          return AlertDialog(
            title: const Text('Xếp lịch trình / Lịch tập'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: branch,
                    items: [
                      for (final b in _branches)
                        DropdownMenuItem(value: b, child: Text(b)),
                    ],
                    onChanged: (v) => setDialogState(() => branch = v ?? branch),
                    decoration: const InputDecoration(labelText: 'Chi nhánh'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: classType,
                    items: [
                      for (final c in classTypes)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => classType = v ?? classType),
                    decoration: const InputDecoration(labelText: 'Loại lớp / ca'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: trainerName,
                    items: [
                      for (final t in _trainers)
                        DropdownMenuItem(
                          value: '${t['name']}',
                          child: Text('${t['name']}'),
                        ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => trainerName = v ?? trainerName),
                    decoration: const InputDecoration(labelText: 'PT phụ trách'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time),
                    title: Text('Giờ bắt đầu: $hh:$mm'),
                    trailing: TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: startTime,
                        );
                        if (picked != null) {
                          setDialogState(() => startTime = picked);
                        }
                      },
                      child: const Text('Đổi giờ'),
                    ),
                  ),
                  const Text(
                    'Ngày tập trong tuần',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final d in allDays)
                        FilterChip(
                          label: Text(d),
                          selected: days.contains(d),
                          onSelected: (selected) {
                            setDialogState(() {
                              if (selected) {
                                days.add(d);
                              } else {
                                days.remove(d);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Xem trước: $hh:$mm - $classType ($dayText) • $trainerName • $branch',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: days.isEmpty ? null : () => Navigator.pop(ctx, true),
                child: const Text('Thêm lịch'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      final hh = startTime.hour.toString().padLeft(2, '0');
      final mm = startTime.minute.toString().padLeft(2, '0');
      final entry =
          '$hh:$mm - $classType (${days.join('/')}) • $trainerName • $branch';
      setState(() => _schedules.insert(0, entry));
      await _savePublicContent();
    }
  }

  Future<void> _showPromotionPickerDialog() async {
    int discountPercent = 15;
    String targetPackage =
        _packages.isNotEmpty ? _packages.first : 'Gói Gym tháng';
    DateTime expiry = DateTime.now().add(const Duration(days: 30));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final expText =
              '${expiry.day.toString().padLeft(2, '0')}/${expiry.month.toString().padLeft(2, '0')}/${expiry.year}';
          return AlertDialog(
            title: const Text('Tạo ưu đãi hội viên mới'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mức giảm',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in const [10, 15, 20, 30])
                      ChoiceChip(
                        label: Text('-$p%'),
                        selected: discountPercent == p,
                        onSelected: (_) =>
                            setDialogState(() => discountPercent = p),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: targetPackage,
                  items: [
                    for (final pkg in _packages)
                      DropdownMenuItem(value: pkg, child: Text(pkg)),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => targetPackage = v ?? targetPackage),
                  decoration: const InputDecoration(labelText: 'Áp dụng cho gói'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: Text('Hạn ưu đãi: $expText'),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: expiry,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setDialogState(() => expiry = picked);
                    },
                    child: const Text('Chọn ngày'),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Lưu ưu đãi'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      final expText =
          '${expiry.day.toString().padLeft(2, '0')}/${expiry.month.toString().padLeft(2, '0')}/${expiry.year}';
      setState(() {
        _promotions.insert(
          0,
          'Giảm $discountPercent% $targetPackage (HSD: $expText)',
        );
      });
      await _savePublicContent();
    }
  }

  Widget _buildFacilitiesPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (int i = 0; i < _facilities.length; i++) ...[
          _buildFacilityCard(i, _facilities[i]),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildFacilityCard(int index, Map<String, dynamic> f) {
    final equipment = (f['equipment_list'] as List<dynamic>?)
            ?.whereType>()
            .toList() ??
        const >[];
    final totalQty = equipment.fold<int>(
      0,
      (sum, item) => sum + ((item['qty'] as int?) ?? 0),
    );
    final maintenanceCount =
        equipment.where((e) => '${e['status']}' != 'Tốt').length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.apartment, color: Color(0xFF0284C7)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${f['name'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: Text('${f['condition'] ?? 'Hoạt động'}')),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _openGoogleMaps(f),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map_outlined, color: Color(0xFF0369A1)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${f['address'] ?? ''}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Tọa độ: ${f['lat']}, ${f['lng']} • Nhấn mở Google Maps',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF0369A1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: Color(0xFF0369A1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                Text('Giờ mở cửa: ${f['hours'] ?? '06:00 - 22:00'}'),
                Text('Sĩ số: ${f['capacity'] ?? '-'}'),
                Text('Tổng thiết bị: $totalQty'),
                Text(
                  'Cần bảo trì: $maintenanceCount',
                  style: TextStyle(
                    color: maintenanceCount > 0
                        ? const Color(0xFFD97706)
                        : const Color(0xFF059669),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Danh mục thiết bị',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddEquipmentDialog(index),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm thiết bị'),
                ),
              ],
            ),
            for (int j = 0; j < equipment.length; j++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fitness_center, size: 18),
                title: Text('${equipment[j]['name']} (x${equipment[j]['qty']})'),
                subtitle: Text('Khu: ${equipment[j]['zone']}'),
                trailing: DropdownButton<String>(
                  value: '${equipment[j]['status']}',
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'Tốt', child: Text('Tốt')),
                    DropdownMenuItem(value: 'Bảo trì', child: Text('Bảo trì')),
                    DropdownMenuItem(value: 'Hỏng', child: Text('Hỏng')),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => equipment[j]['status'] = val);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddEquipmentDialog(int facilityIndex) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '2');
    String zone = 'Cardio';
    String status = 'Tốt';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Thêm thiết bị mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên thiết bị'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: zone,
                items: const [
                  DropdownMenuItem(value: 'Cardio', child: Text('Cardio')),
                  DropdownMenuItem(value: 'Tạ tự do', child: Text('Tạ tự do')),
                  DropdownMenuItem(value: 'Máy khối', child: Text('Máy khối')),
                  DropdownMenuItem(value: 'Sàn Yoga', child: Text('Sàn Yoga')),
                  DropdownMenuItem(value: 'Pilates', child: Text('Pilates')),
                ],
                onChanged: (v) => setDialogState(() => zone = v ?? 'Cardio'),
                decoration: const InputDecoration(labelText: 'Khu vực'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Số lượng'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'Tốt', child: Text('Tốt')),
                  DropdownMenuItem(value: 'Bảo trì', child: Text('Bảo trì')),
                  DropdownMenuItem(value: 'Hỏng', child: Text('Hỏng')),
                ],
                onChanged: (v) => setDialogState(() => status = v ?? 'Tốt'),
                decoration: const InputDecoration(labelText: 'Tình trạng'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                setState(() {
                  final list =
                      _facilities[facilityIndex]['equipment_list'] as List?;
                  list?.add({
                    'name': nameCtrl.text.trim(),
                    'zone': zone,
                    'qty': qty,
                    'status': status,
                  });
                });
                Navigator.pop(ctx);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    qtyCtrl.dispose();
  }

  Widget _buildMembersPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Danh sách hội viên (${_members.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openMemberForm(),
              icon: const Icon(Icons.person_add),
              label: const Text('Thêm hội viên'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _members.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('${_members[i]['name'] ?? ''}'),
              subtitle: Text(
                '${_members[i]['code'] ?? _members[i]['phone'] ?? ''} • ${_members[i]['branch'] ?? ''}\n'
                '${_members[i]['height'] ?? ''} • ${_members[i]['weight'] ?? ''} • ${_members[i]['assessment'] ?? _members[i]['bio'] ?? ''}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Sửa hội viên',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openMemberForm(index: i),
                  ),
                  TextButton(
                    onPressed: () {
                      final code =
                          '${_members[i]['code'] ?? _members[i]['phone'] ?? ''}';
                      setState(() {
                        _selectedLogMemberCode = code;
                        _selectedPage = 'Nhật ký & Chỉ số';
                      });
                    },
                    child: const Text('Nhật ký'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openMemberForm({int? index}) async {
    final existing = index == null ? null : _members[index];
    final saved = await showMemberFormSheet(
      context,
      existing: existing,
      branches: _branches,
    );
    if (saved == null || !mounted) return;

    final name = (saved['name'] ?? '').toString().trim();
    if (name.isEmpty) return;

    final phoneOrCode = (saved['phone'] ?? saved['code'] ?? '').toString().trim();
    final ageVal = saved['age'];
    final ageText = (ageVal == null || ageVal.toString().trim().isEmpty)
        ? ''
        : '${ageVal.toString().trim()} tuổi';

    final merged = <String, dynamic>{
      ...(existing ?? <String, dynamic>{}),
      ...saved,
      'name': name,
      'code': phoneOrCode.isEmpty
          ? (existing?['code'] ?? 'member_${DateTime.now().millisecondsSinceEpoch}')
          : phoneOrCode,
      'status': saved['isNew'] == true ? 'HOI_VIEN_MOI' : 'HOI_VIEN',
      'height': existing?['height'] ?? '170 cm',
      'weight': existing?['weight'] ?? '65.0 kg',
      'body_fat': existing?['body_fat'] ?? '18%',
      'assessment': (saved['bio'] ?? '').toString().trim().isNotEmpty
          ? saved['bio']
          : (ageText.isEmpty ? 'Hội viên mới đăng ký' : ageText),
    };

    setState(() {
      if (index == null) {
        _members.insert(0, merged);
      } else {
        _members[index] = merged;
      }
      final code = merged['code'].toString();
      _memberLogs.putIfAbsent(code, () => >[]);
      _selectedLogMemberCode = code;
    });

    await _savePublicContent();
  }

  Widget _buildMemberLogsPage() {
    final validCodes = _members
        .map((m) => '${m['code'] ?? m['phone'] ?? ''}')
        .where((c) => c.isNotEmpty)
        .toList();
    if (validCodes.isNotEmpty && !validCodes.contains(_selectedLogMemberCode)) {
      _selectedLogMemberCode = validCodes.first;
    }
    final logs =
        _memberLogs[_selectedLogMemberCode] ?? const >[];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue:
                    validCodes.contains(_selectedLogMemberCode)
                        ? _selectedLogMemberCode
                        : null,
                decoration: const InputDecoration(
                  labelText: 'Chọn hội viên',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final m in _members)
                    DropdownMenuItem(
                      value: '${m['code'] ?? m['phone'] ?? ''}',
                      child: Text('${m['name']}'),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedLogMemberCode = v);
                },
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: () => _showAddDailyLogDialog(_selectedLogMemberCode),
              icon: const Icon(Icons.add),
              label: const Text('Ghi buổi'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (logs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Hội viên chưa có nhật ký tập theo ngày.'),
            ),
          )
        else
          for (int i = 0; i < logs.length; i++) ...[
            _buildDailyLogCard(
              entry: logs[i],
              previous: i + 1 < logs.length ? logs[i + 1] : null,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _buildDailyLogCard({
    required Map<String, dynamic> entry,
    Map<String, dynamic>? previous,
  }) {
    final weight = (entry['weight_kg'] as num?)?.toDouble() ?? 0;
    final prevWeight = (previous?['weight_kg'] as num?)?.toDouble();
    final weightDelta = prevWeight == null ? null : (weight - prevWeight);
    final exercises = (entry['exercises'] as List<dynamic>?)
            ?.whereType>()
            .toList() ??
        const >[];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: Color(0xFF0284C7),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${entry['date']} • ${entry['session']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text('RPE ${entry['rpe'] ?? '-'}/10'),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(
                    weightDelta == null
                        ? 'Cân nặng: $weight kg'
                        : 'Cân nặng: $weight kg (${weightDelta >= 0 ? '+' : ''}${weightDelta.toStringAsFixed(1)})',
                  ),
                ),
                Chip(label: Text('Mỡ: ${entry['body_fat_pct'] ?? '-'}%')),
                Chip(label: Text('Eo: ${entry['waist_cm'] ?? '-'} cm')),
                Chip(label: Text('Ngực: ${entry['chest_cm'] ?? '-'} cm')),
                Chip(
                  label: Text('Thời lượng: ${entry['duration_min'] ?? '-'} phút'),
                ),
              ],
            ),
            const Divider(height: 16),
            for (final ex in exercises)
              Text('• ${ex['name']}: ${ex['sets']} (${ex['load']})'),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDailyLogDialog(String memberCode) async {
    DateTime pickedDate = DateTime.now();
    String session = 'Gym thân trên';
    final weightCtrl = TextEditingController(text: '72.0');
    final fatCtrl = TextEditingController(text: '18.0');
    final waistCtrl = TextEditingController(text: '81.0');
    final chestCtrl = TextEditingController(text: '99.0');
    int rpe = 8;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dateStr =
              '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
          return AlertDialog(
            title: const Text('Ghi nhật ký & chỉ số ngày'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event),
                    title: Text('Ngày tập: $dateStr'),
                    trailing: TextButton(
                      onPressed: () async {
                        final p = await showDatePicker(
                          context: ctx,
                          initialDate: pickedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (p != null) setDialogState(() => pickedDate = p);
                      },
                      child: const Text('Chọn'),
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: session,
                    items: const [
                      DropdownMenuItem(
                        value: 'Gym thân trên',
                        child: Text('Gym thân trên'),
                      ),
                      DropdownMenuItem(
                        value: 'Leg Day & Core',
                        child: Text('Leg Day & Core'),
                      ),
                      DropdownMenuItem(
                        value: 'Yoga & Giãn cơ',
                        child: Text('Yoga & Giãn cơ'),
                      ),
                      DropdownMenuItem(
                        value: 'Cardio HIIT',
                        child: Text('Cardio HIIT'),
                      ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => session = v ?? session),
                    decoration: const InputDecoration(labelText: 'Buổi tập'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: weightCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Cân nặng (kg)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: fatCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Mỡ (%)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: waistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Eo (cm)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: chestCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Ngực (cm)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('RPE: '),
                      Expanded(
                        child: Slider(
                          value: rpe.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          label: '$rpe',
                          onChanged: (v) => setDialogState(() => rpe = v.round()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () {
                  setState(() {
                    final list = _memberLogs.putIfAbsent(
                      memberCode,
                      () => >[],
                    );
                    list.insert(0, {
                      'date': dateStr,
                      'session': session,
                      'weight_kg':
                          double.tryParse(weightCtrl.text.trim()) ?? 0,
                      'body_fat_pct':
                          double.tryParse(fatCtrl.text.trim()) ?? 0,
                      'waist_cm': double.tryParse(waistCtrl.text.trim()) ?? 0,
                      'chest_cm': double.tryParse(chestCtrl.text.trim()) ?? 0,
                      'duration_min': 60,
                      'rpe': rpe,
                      'exercises': [
                        {
                          'name': 'Bài chính theo giáo án',
                          'sets': '4x10',
                          'load': 'Theo PT',
                        },
                      ],
                    });
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Lưu buổi tập'),
              ),
            ],
          );
        },
      ),
    );

    weightCtrl.dispose();
    fatCtrl.dispose();
    waistCtrl.dispose();
    chestCtrl.dispose();
  }

  Widget _buildRevenuePage() {
    final filtered = _revenueFilter == 'Tất cả'
        ? _revenueTransactions
        : _revenueTransactions
            .where((e) => e['status'] == _revenueFilter)
            .toList();

    final paidTotal = _revenueTransactions
        .where((e) => e['status'] == 'Đã thanh toán')
        .fold<int>(0, (sum, e) => sum + ((e['amount'] as int?) ?? 0));
    final pendingTotal = _revenueTransactions
        .where((e) => e['status'] != 'Đã thanh toán')
        .fold<int>(0, (sum, e) => sum + ((e['amount'] as int?) ?? 0));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Quản lý doanh thu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            FilledButton.icon(
              onPressed: _showAddTransactionDialog,
              icon: const Icon(Icons.add),
              label: const Text('Tạo phiếu thu'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(
              'Đã thu',
              _formatVnd(paidTotal),
              Icons.check_circle,
              const [Color(0xFF047857), Color(0xFF34D399)],
            ),
            _statCard(
              'Chờ xác nhận',
              _formatVnd(pendingTotal),
              Icons.hourglass_top,
              const [Color(0xFFB45309), Color(0xFFFBBF24)],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            for (final status in const [
              'Tất cả',
              'Đã thanh toán',
              'Chờ xác nhận',
            ])
              ChoiceChip(
                label: Text(status),
                selected: _revenueFilter == status,
                onSelected: (_) => setState(() => _revenueFilter = status),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final tx in filtered)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: tx['status'] == 'Đã thanh toán'
                    ? const Color(0xFFD1FAE5)
                    : const Color(0xFFFEF3C7),
                child: Icon(
                  tx['status'] == 'Đã thanh toán'
                      ? Icons.payments
                      : Icons.schedule,
                  color: tx['status'] == 'Đã thanh toán'
                      ? const Color(0xFF059669)
                      : const Color(0xFFD97706),
                ),
              ),
              title: Text(
                '${tx['member']} • ${_formatVnd((tx['amount'] as int?) ?? 0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${tx['code']} • ${tx['package']}\n${tx['branch']} • ${tx['method']} • ${tx['date']}',
              ),
              isThreeLine: true,
              trailing: Text(
                '${tx['status']}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tx['status'] == 'Đã thanh toán'
                      ? const Color(0xFF059669)
                      : const Color(0xFFD97706),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddTransactionDialog() async {
    String selectedMember =
        _members.isNotEmpty ? '${_members.first['name']}' : 'Huỳnh Ngọc Lâm';
    String selectedPkg =
        _packages.isNotEmpty ? _packages.first : 'Gói Gym tháng';
    final amountCtrl = TextEditingController(text: '850000');
    String status = 'Đã thanh toán';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tạo phiếu thu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedMember,
                  items: [
                    for (final m in _members)
                      DropdownMenuItem(
                        value: '${m['name']}',
                        child: Text('${m['name']}'),
                      ),
                  ],
                  onChanged: (v) => setDialogState(
                    () => selectedMember = v ?? selectedMember,
                  ),
                  decoration: const InputDecoration(labelText: 'Hội viên'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedPkg,
                  items: [
                    for (final p in _packages)
                      DropdownMenuItem(value: p, child: Text(p)),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedPkg = v ?? selectedPkg),
                  decoration: const InputDecoration(labelText: 'Gói tập'),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Số tiền (VNĐ)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  items: const [
                    DropdownMenuItem(
                      value: 'Đã thanh toán',
                      child: Text('Đã thanh toán'),
                    ),
                    DropdownMenuItem(
                      value: 'Chờ xác nhận',
                      child: Text('Chờ xác nhận'),
                    ),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => status = v ?? 'Đã thanh toán'),
                  decoration: const InputDecoration(labelText: 'Trạng thái'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
                final now = DateTime.now();
                final dateStr =
                    '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
                setState(() {
                  _revenueTransactions.insert(0, {
                    'code': 'HD-2027-0${_revenueTransactions.length + 1}',
                    'member': selectedMember,
                    'package': selectedPkg,
                    'branch': _branches.first,
                    'amount': amt,
                    'method': 'Chuyển khoản',
                    'date': dateStr,
                    'status': status,
                  });
                });
                Navigator.pop(ctx);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    amountCtrl.dispose();
  }

  Widget _buildTrainersPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Hồ sơ PT & Pháp lý (${_trainers.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _showAddTrainerDialog,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Thêm PT'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _trainers.length; i++)
          _buildTrainerCard(i, _trainers[i]),
      ],
    );
  }

  Widget _buildTrainerCard(int index, Map<String, dynamic> t) {
    final licDays = _daysUntil(t['license_expiry']);
    final healthDays = _daysUntil(t['health_check_expiry']);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE0F2FE),
                  child: Text(
                    '${t['name'] ?? 'PT'}'.characters.first,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t['name'] ?? ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${t['specialty'] ?? ''} • ${t['branch'] ?? ''}',
                        style: const TextStyle(color: Color(0xFF475569)),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Gia hạn chứng chỉ / khám sức khỏe',
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => _showRenewTrainerDialog(index, t),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                Text('SĐT: ${t['phone'] ?? 'Chưa có'}'),
                Text('Ca: ${t['shift'] ?? 'Chưa xếp'}'),
                Text('Kinh nghiệm: ${t['experience'] ?? ''}'),
                Text('Học viên: ${t['active_clients'] ?? 0}'),
                Text('Đánh giá: ${t['rating'] ?? 5.0} ⭐'),
              ],
            ),
            const Divider(height: 18),
            _buildExpiryBanner(
              icon: Icons.verified_user_outlined,
              label:
                  'Chứng chỉ: ${t['license_name'] ?? 'Chưa cập nhật'} (${t['license_code'] ?? '-'})',
              detail:
                  'Cấp bởi: ${t['license_issuer'] ?? '-'} • Hết hạn: ${_formatShortDate(t['license_expiry'])}',
              daysLeft: licDays,
            ),
            const SizedBox(height: 8),
            _buildExpiryBanner(
              icon: Icons.health_and_safety_outlined,
              label:
                  'Giấy khám sức khỏe định kỳ (${t['health_facility'] ?? 'Chưa cập nhật'})',
              detail:
                  'Khám: ${_formatShortDate(t['health_check_date'])} • Tái khám: ${_formatShortDate(t['health_check_expiry'])}',
              daysLeft: healthDays,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpiryBanner({
    required IconData icon,
    required String label,
    required String detail,
    required int? daysLeft,
  }) {
    final isExpired = daysLeft != null && daysLeft < 0;
    final isSoon = daysLeft != null && daysLeft >= 0 && daysLeft <= 30;
    final color = isExpired
        ? const Color(0xFFDC2626)
        : isSoon
            ? const Color(0xFFD97706)
            : const Color(0xFF059669);
    final statusText = daysLeft == null
        ? 'Thiếu hạn'
        : isExpired
            ? 'Quá hạn ${daysLeft.abs()} ngày'
            : isSoon
                ? 'Còn $daysLeft ngày'
                : 'Còn hạn';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(detail, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            statusText,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTrainerDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final specCtrl = TextEditingController();
    final licNameCtrl = TextEditingController();
    final licCodeCtrl = TextEditingController();
    final facilityCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm Huấn luyện viên (PT)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Họ và tên PT'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
              ),
              TextField(
                controller: specCtrl,
                decoration: const InputDecoration(labelText: 'Chuyên môn'),
              ),
              TextField(
                controller: licNameCtrl,
                decoration:
                    const InputDecoration(labelText: 'Chứng chỉ hành nghề'),
              ),
              TextField(
                controller: licCodeCtrl,
                decoration: const InputDecoration(labelText: 'Số chứng chỉ'),
              ),
              TextField(
                controller: facilityCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nơi khám sức khỏe định kỳ'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final now = DateTime.now();
              setState(() {
                _trainers.insert(0, {
                  'id': _trainers.length + 1,
                  'name': nameCtrl.text.trim(),
                  'phone': phoneCtrl.text.trim().isEmpty
                      ? 'Chưa cập nhật'
                      : phoneCtrl.text.trim(),
                  'specialty': specCtrl.text.trim().isEmpty
                      ? 'Gym & Fitness'
                      : specCtrl.text.trim(),
                  'branch': _branches.isNotEmpty
                      ? _branches.first
                      : 'Chi nhánh Quận 1',
                  'shift': 'Sáng (06:00 - 14:00)',
                  'experience': 'Mới cập nhật',
                  'active_clients': 0,
                  'rating': 5.0,
                  'status': 'Đang hoạt động',
                  'license_name': licNameCtrl.text.trim().isEmpty
                      ? 'Chứng chỉ PT cơ bản'
                      : licNameCtrl.text.trim(),
                  'license_code': licCodeCtrl.text.trim().isEmpty
                      ? 'CHUA-CAP'
                      : licCodeCtrl.text.trim(),
                  'license_issuer': 'Cơ quan cấp phép',
                  'license_expiry':
                      now.add(const Duration(days: 365)).toIso8601String(),
                  'health_facility': facilityCtrl.text.trim().isEmpty
                      ? 'Chưa cập nhật'
                      : facilityCtrl.text.trim(),
                  'health_check_date': now.toIso8601String(),
                  'health_check_expiry':
                      now.add(const Duration(days: 365)).toIso8601String(),
                  'description': 'Huấn luyện viên cá nhân.',
                });
              });
              Navigator.pop(ctx);
              await _saveManagement();
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    specCtrl.dispose();
    licNameCtrl.dispose();
    licCodeCtrl.dispose();
    facilityCtrl.dispose();
  }

  Future<void> _showRenewTrainerDialog(
    int index,
    Map<String, dynamic> trainer,
  ) async {
    final licCodeCtrl =
        TextEditingController(text: '${trainer['license_code'] ?? ''}');
    final facilityCtrl =
        TextEditingController(text: '${trainer['health_facility'] ?? ''}');
    final shiftCtrl = TextEditingController(text: '${trainer['shift'] ?? ''}');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cập nhật hồ sơ • ${trainer['name']}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: shiftCtrl,
                decoration: const InputDecoration(labelText: 'Ca làm việc'),
              ),
              TextField(
                controller: licCodeCtrl,
                decoration: const InputDecoration(labelText: 'Số chứng chỉ'),
              ),
              TextField(
                controller: facilityCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nơi khám sức khỏe định kỳ'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final now = DateTime.now();
              setState(() {
                _trainers[index] = {
                  ...trainer,
                  'shift': shiftCtrl.text.trim(),
                  'license_code': licCodeCtrl.text.trim(),
                  'license_expiry':
                      now.add(const Duration(days: 365)).toIso8601String(),
                  'health_facility': facilityCtrl.text.trim(),
                  'health_check_date': now.toIso8601String(),
                  'health_check_expiry':
                      now.add(const Duration(days: 365)).toIso8601String(),
                };
              });
              Navigator.pop(ctx);
              await _saveManagement();
            },
            child: const Text('Gia hạn 1 năm'),
          ),
        ],
      ),
    );

    licCodeCtrl.dispose();
    facilityCtrl.dispose();
    shiftCtrl.dispose();
  }

  Widget _buildOperationsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.apartment),
            title: const Text('Tổng hợp vận hành'),
            subtitle: Text(
              'Chi nhánh: ${_managementBranches.length} • Phòng: ${_managementRooms.length} • Gói: ${_managementPlans.length} • Lớp: ${_managementClasses.length}',
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saveManagement,
          icon: const Icon(Icons.sync),
          label: const Text('Đồng bộ vận hành lên Server'),
        ),
      ],
    );
  }

  Widget _buildCheckInPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _adminCheckInQrController,
                  decoration: const InputDecoration(
                    labelText: 'Nhập hoặc quét mã QR hội viên',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _adminCheckInResult =
                          'Đã xác nhận check-in: ${_adminCheckInQrController.text.trim()}';
                    });
                  },
                  child: const Text('Xác nhận Check-in'),
                ),
                if (_adminCheckInResult.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(_adminCheckInResult),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.notifications_active),
            title: const Text('Cảnh báo từ hệ thống'),
            subtitle: Text(
              _reportAlerts == null
                  ? 'Đang chờ dữ liệu cảnh báo hội viên...'
                  : _reportAlerts.toString(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportsPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Phân công PT & đánh giá'),
            subtitle: Text(
              'Phân công: ${_trainerAssignments.length} • Đánh giá: ${_trainerReviews.length}',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingBookingCard(Map<String, dynamic> booking) {
    final rawColor = booking['color'];
    final int colorValue = rawColor is int
        ? rawColor
        : int.tryParse(rawColor.toString()) ?? 0xFF0284C7;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(colorValue),
          child: const Icon(Icons.schedule, color: Colors.white),
        ),
        title: Text('${booking['time']} • ${booking['title']}'),
        subtitle: Text('${booking['member']} • ${booking['branch']}'),
        trailing: Chip(label: Text('${booking['status']}')),
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    List<Color> colors,
  ) {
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
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
            Text(
              _syncStatusText(),
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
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
      body: _buildCurrentPage(),
    );
  }
}