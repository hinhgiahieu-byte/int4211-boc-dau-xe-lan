import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'gym_api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final GymApiService _apiService = GymApiService();

  final GlobalKey<FormState> _qrFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _bookingFormKey = GlobalKey<FormState>();

  final TextEditingController _qrController = TextEditingController(text: 'QR-HV-0002');
  final TextEditingController _buoiHocController = TextEditingController(text: '1');
  final TextEditingController _hoiVienController = TextEditingController(text: '1');

  Timer? _syncTimer;
  int _currentTab = 0;
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _errorMessage;
  String _resultText = 'Chưa có dữ liệu phản hồi từ máy chủ...';
  DateTime? _lastSyncTime;

  // Dữ liệu THẬT từ Render API
  List<dynamic> _sessions = [];
  List<dynamic> _myBookings = [];

  @override
  void initState() {
    super.initState();
    _syncAllData(silent: false);
    // Tự động đồng bộ mỗi 8 giây để thấy thay đổi từ App Admin
    _syncTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted && !_isLoading && !_isSyncing) {
        _syncAllData(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _qrController.dispose();
    _buoiHocController.dispose();
    _hoiVienController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  int get _currentMemberId => int.tryParse(_hoiVienController.text.trim()) ?? 1;

  String? _validatePositiveInt(String? value, String label) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return '$label phải là số nguyên dương';
    }
    return null;
  }

  /// Lấy danh sách trả về từ nhiều dạng JSON phổ biến: List, {data: []}, {items: []}, {sessions: []}, {bookings: []}
  List<dynamic> _extractList(dynamic raw, List<String> possibleKeys) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      for (final key in possibleKeys) {
        if (raw[key] is List) return raw[key] as List;
      }
    }
    return [];
  }

  Future<void> _syncAllData({bool silent = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        _apiService.getSessions(),
        _apiService.getPersonalBookings(memberId: _currentMemberId),
      ]);

      if (!mounted) return;
      final sessionRes = results[0];
      final bookingRes = results[1];

      setState(() {
        if (sessionRes.isOk) {
          _sessions = _extractList(sessionRes.data, ['data', 'sessions', 'items']);
        }
        if (bookingRes.isOk) {
          _myBookings = _extractList(bookingRes.data, ['data', 'bookings', 'items']);
        }
        if (!sessionRes.isOk || !bookingRes.isOk) {
          _errorMessage = sessionRes.error ?? bookingRes.error;
        }
        _lastSyncTime = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      if (!silent) {
        setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      _isSyncing = false;
      if (mounted && !silent) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _runAction(
    Future<GymApiResponse> Function() action, {
    String? successMessage,
    bool syncAfter = false,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await action();
      if (!mounted) return;

      setState(() {
        if (res.statusCode == 401) {
          _errorMessage = 'Phiên đăng nhập hết hạn (401). Vui lòng đăng nhập lại.';
        } else if (res.error != null) {
          _errorMessage = res.error;
        }
        _resultText = 'HTTP Status: ${res.statusCode}\n\n${res.data}';
      });

      if (res.isOk) {
        if (successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(successMessage), backgroundColor: const Color(0xFF059669)),
          );
        }
        if (syncAfter) {
          await _syncAllData(silent: true);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage ?? 'Lỗi máy chủ (${res.statusCode})'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = msg);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmCancelBooking(int bookingId, String className) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận hủy đặt chỗ'),
        content: Text(
          'Hủy buổi "$className" (mã phiếu #$bookingId)?\n'
          'Thao tác sẽ cập nhật lên máy chủ để App Admin đồng bộ ngay.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Giữ lại')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await _runAction(
      () => _apiService.cancelBooking(bookingId),
      successMessage: 'Đã hủy lịch #$bookingId trên máy chủ!',
      syncAfter: true,
    );
  }

  String _syncLabel() {
    if (_lastSyncTime == null) return 'Chưa đồng bộ';
    final h = _lastSyncTime!.hour.toString().padLeft(2, '0');
    final m = _lastSyncTime!.minute.toString().padLeft(2, '0');
    final s = _lastSyncTime!.second.toString().padLeft(2, '0');
    return 'Đồng bộ lúc $h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildSessionsTab(),
      _buildBookingsTab(),
      _buildQrTab(),
      _buildSystemTab(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INT4211 • Gym & Yoga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            Text(_syncLabel(), style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          ],
        ),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Đồng bộ ngay',
            onPressed: _isLoading ? null : () => _syncAllData(silent: false),
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: Stack(
        children: [
          IndexedStack(index: _currentTab, children: pages),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.25),
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Lịch lớp'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Đặt chỗ'),
          NavigationDestination(icon: Icon(Icons.qr_code_2_outlined), selectedIcon: Icon(Icons.qr_code_2), label: 'Check-in'),
          NavigationDestination(icon: Icon(Icons.analytics_outlined), selectedIcon: Icon(Icons.analytics), label: 'Hệ thống'),
        ],
      ),
    );
  }

  Widget _buildSessionsTab() {
    return RefreshIndicator(
      onRefresh: () => _syncAllData(silent: false),
      child: _sessions.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 60),
                const Icon(Icons.cloud_sync, size: 56, color: Color(0xFF64748B)),
                const SizedBox(height: 12),
                const Text(
                  'Chưa có buổi học nào từ API\nhoặc kéo xuống để tải lại.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF475569)),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () => _syncAllData(silent: false),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tải lịch lớp từ Server'),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final item = _sessions[index] as Map<String, dynamic>;
                final id = int.tryParse('${item['id'] ?? item['buoi_hoc_id'] ?? 1}') ?? 1;
                final name = '${item['ten_lop'] ?? item['name'] ?? 'Buổi học #$id'}';
                final date = '${item['ngay_hoc'] ?? item['ngay'] ?? ''}';
                final room = '${item['ten_phong'] ?? item['room'] ?? 'Phòng tập'}';
                final status = '${item['trang_thai'] ?? 'MO'}';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      child: Text('$id'),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$date • $room • Trạng thái: $status'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        _buoiHocController.text = '$id';
                        setState(() => _currentTab = 1);
                      },
                      child: const Text('Đặt'),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildBookingsTab() {
    return RefreshIndicator(
      onRefresh: () => _syncAllData(silent: false),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionCard(
            title: 'Đặt chỗ / Hàng chờ lớp học (BR-01)',
            children: [
              Form(
                key: _bookingFormKey,
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _buoiHocController,
                        keyboardType: TextInputType.number,
                        validator: (v) => _validatePositiveInt(v, 'Buổi học ID'),
                        decoration: const InputDecoration(labelText: 'Buổi học ID', filled: true, fillColor: Color(0xFFF8FAFC)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hoiVienController,
                        keyboardType: TextInputType.number,
                        validator: (v) => _validatePositiveInt(v, 'Hội viên ID'),
                        decoration: const InputDecoration(labelText: 'Hội viên ID', filled: true, fillColor: Color(0xFFF8FAFC)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isLoading
                    ? null
                    : () {
                        if (!_bookingFormKey.currentState!.validate()) return;
                        _runAction(
                          () => _apiService.createBooking(
                            buoiHocId: int.parse(_buoiHocController.text.trim()),
                            hoiVienId: int.parse(_hoiVienController.text.trim()),
                          ),
                          successMessage: 'Đã gửi đặt chỗ! Danh sách đang đồng bộ...',
                          syncAfter: true,
                        );
                      },
                icon: const Icon(Icons.bookmark_add),
                label: const Text('Gửi yêu cầu Đặt chỗ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Phiếu đặt chỗ từ Server (tự đồng bộ)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          if (_myBookings.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('Chưa có phiếu đặt chỗ nào.')),
              ),
            )
          else
            ..._myBookings.map((raw) {
              final b = raw as Map<String, dynamic>;
              final bookingId = int.tryParse('${b['id'] ?? 0}') ?? 0;
              final status = '${b['trang_thai'] ?? 'DA_DAT'}';
              final title = '${b['ten_lop'] ?? 'Buổi học #${b['buoi_hoc_id'] ?? bookingId}'}';
              final isCancelled = status == 'HUY';
              final isWaiting = status == 'CHO';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    isCancelled
                        ? Icons.cancel
                        : (isWaiting ? Icons.hourglass_top : Icons.check_circle),
                    color: isCancelled
                        ? Colors.grey
                        : (isWaiting ? const Color(0xFFD97706) : const Color(0xFF059669)),
                  ),
                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('Mã phiếu #$bookingId • Trạng thái: $status'),
                  trailing: (isCancelled || bookingId <= 0)
                      ? null
                      : IconButton(
                          tooltip: 'Hủy đặt chỗ trên server',
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _confirmCancelBooking(bookingId, title),
                        ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildQrTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionCard(
          title: 'Check-in QR Hội viên (BR-02)',
          children: [
            Form(
              key: _qrFormKey,
              child: TextFormField(
                controller: _qrController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập mã QR' : null,
                decoration: const InputDecoration(
                  labelText: 'Mã QR hội viên',
                  prefixIcon: Icon(Icons.qr_code),
                  filled: true,
                  fillColor: Color(0xFFF8FAFC),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () {
                      if (!_qrFormKey.currentState!.validate()) return;
                      _runAction(
                        () => _apiService.checkInQr(maQr: _qrController.text.trim()),
                        successMessage: 'Check-in QR thành công!',
                        syncAfter: true,
                      );
                    },
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Thực hiện Check-in QR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSystemTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionCard(
          title: 'Cảnh báo & Trạng thái hệ thống (BR-04)',
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () => _runAction(() => _apiService.getMemberAlerts(), successMessage: 'Đã tải cảnh báo'),
                    icon: const Icon(Icons.notifications_active, color: Color(0xFFD97706)),
                    label: const Text('Cảnh báo HV', style: TextStyle(color: Color(0xFFD97706))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () => _runAction(() => _apiService.checkHealth(), successMessage: 'Máy chủ đang chạy'),
                    icon: const Icon(Icons.health_and_safety, color: Color(0xFF0284C7)),
                    label: const Text('Health API', style: TextStyle(color: Color(0xFF0284C7))),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Phản hồi từ Server:', style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white70, size: 18),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _resultText));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã copy phản hồi')),
                      );
                    },
                  ),
                ],
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('Lỗi: $_errorMessage', style: const TextStyle(color: Colors.redAccent)),
                ),
              SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  child: SelectableText(
                    _resultText,
                    style: const TextStyle(color: Color(0xFFE2E8F0), fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}