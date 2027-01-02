import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_media;

class GymApiResponse {
  const GymApiResponse({
    required this.statusCode,
    required this.data,
    this.error,
  });

  final int statusCode;
  final dynamic data;
  final String? error;

  bool get isOk => error == null && statusCode >= 200 && statusCode < 300;
  bool get isUnauthorized => statusCode == 401;
}

class GymApiService {
  GymApiService({
    this.baseUrl = 'https://int4211-gym-yoga-api.onrender.com',
    this.timeout = const Duration(seconds: 90),
    this.token,
    this.onUnauthorized,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final String? token;
  final Future<void> Function()? onUnauthorized;
  final http.Client _client;

  Uri _buildUri(String path, [Map<String, String>? query]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanBase = normalizedBase.endsWith('/api')
        ? normalizedBase.substring(0, normalizedBase.length - 4)
        : normalizedBase;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$cleanBase$normalizedPath');
    if (query == null || query.isEmpty) return uri;
    final cleaned = <String, String>{
      for (final entry in query.entries)
        if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
    };
    return uri.replace(queryParameters: cleaned.isEmpty ? null : cleaned);
  }

  Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<GymApiResponse> login({
    required String email,
    required String password,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/auth/login'),
            headers: _jsonHeaders,
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> register({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/auth/register'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
              'fullName': fullName.trim(),
              if (phoneNumber != null && phoneNumber.trim().isNotEmpty)
                'phoneNumber': phoneNumber.trim(),
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getPublicContent() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/content'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> updatePublicContent({
    required List<String> branches,
    required List<String> packages,
    required List<String> schedules,
    required List<String> promotions,
    required List<Map<String, String>> facilities,
     members,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .put(
            _buildUri('/api/content'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'branches': branches,
              'packages': packages,
              'schedules': schedules,
              'promotions': promotions,
              'facilities': facilities,
              if (members != null) 'members': members,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getTrainers() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/trainers'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getTrainerAssignments() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/trainers/assignments'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> uploadFile({
    required List<int> bytes,
    required String fileName,
    required String mimeType,
    String bucket = 'gym-images',
    String folder = 'uploads',
  }) async {
    return _safeRequest(() async {
      final request = http.MultipartRequest(
        'POST',
        _buildUri('/api/storage/upload'),
      );
      if (token != null && token!.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.fields['bucket'] = bucket;
      request.fields['folder'] = folder;
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: fileName,
          contentType: http_media.MediaType.parse(mimeType),
        ),
      );
      final streamed = await request.send().timeout(timeout);
      final res = await http.Response.fromStream(streamed).timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getManagement() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/management'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> updateManagement({
    required List<Map<String, dynamic>> branches,
    required List<Map<String, dynamic>> rooms,
    required List<Map<String, dynamic>> trainers,
    required List<Map<String, dynamic>> plans,
    required List<Map<String, dynamic>> classes,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .put(
            _buildUri('/api/management'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'branches': branches,
              'rooms': rooms,
              'trainers': trainers,
              'plans': plans,
              'classes': classes,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> updateTrainers(
    List<Map<String, dynamic>> trainers,
  ) async {
    return _safeRequest(() async {
      final res = await _client
          .put(
            _buildUri('/api/trainers'),
            headers: _jsonHeaders,
            body: jsonEncode({'trainers': trainers}),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> createTrainerReview({
    required int trainerId,
    required String memberName,
    required int rating,
    required String comment,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/trainers/reviews'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'trainer_id': trainerId,
              'member_name': memberName,
              'rating': rating,
              'comment': comment,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> replyTrainerReview({
    required int reviewId,
    required String adminReply,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .put(
            _buildUri('/api/trainers/reviews/$reviewId/reply'),
            headers: _jsonHeaders,
            body: jsonEncode({'admin_reply': adminReply}),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> checkHealth() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/health'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> bookSession({
    required int buoiHocId,
    required int hoiVienId,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/bookings'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'buoi_hoc_id': buoiHocId,
              'hoi_vien_id': hoiVienId,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> createBooking({
    required int buoiHocId,
    required int hoiVienId,
  }) {
    return bookSession(
      buoiHocId: buoiHocId,
      hoiVienId: hoiVienId,
    );
  }

  Future<GymApiResponse> getAllBookings({int? sessionId}) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/bookings', {
              if (sessionId != null) 'buoi_hoc_id': '$sessionId',
            }),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> cancelBooking(int bookingId) async {
    return _safeRequest(() async {
      final res = await _client
          .patch(
            _buildUri('/api/bookings/$bookingId/cancel'),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> checkInQr({
    required String maQr,
    int coSoId = 1,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/check-ins/qr'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'ma_qr': maQr.trim(),
              'co_so_id': coSoId,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getSessions({
    String? from,
    String? to,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/bookings/sessions', {
              if (from != null) 'from': from,
              if (to != null) 'to': to,
            }),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getWaitlist(int sessionId) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/bookings/waitlist/$sessionId'),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getMemberAlerts() async {
    return _safeRequest(() async {
      final res = await _client
          .get(_buildUri('/api/alerts/members'), headers: _jsonHeaders)
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getWorkouts({int memberId = 1}) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/personal/workouts', {'member_id': '$memberId'}),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> addWorkout({
    int memberId = 1,
    required String workoutDate,
    required String exerciseName,
    required int sets,
    required int reps,
    double weightKg = 0,
    String notes = '',
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/personal/workouts'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'member_id': memberId,
              'ngay_tap': workoutDate,
              'ten_bai_tap': exerciseName,
              'so_set': sets,
              'so_rep': reps,
              'muc_ta_kg': weightKg,
              'ghi_chu': notes,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getBodyMetrics({int memberId = 1}) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/personal/metrics', {'member_id': '$memberId'}),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> addBodyMetric({
    int memberId = 1,
    required String measuredDate,
    required double heightCm,
    required double weightKg,
    required double bodyFat,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .post(
            _buildUri('/api/personal/metrics'),
            headers: _jsonHeaders,
            body: jsonEncode({
              'member_id': memberId,
              'ngay_do': measuredDate,
              'chieu_cao_cm': heightCm,
              'can_nang_kg': weightKg,
              'ty_le_mo': bodyFat,
            }),
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> getPersonalBookings({
    int memberId = 1,
  }) async {
    return _safeRequest(() async {
      final res = await _client
          .get(
            _buildUri('/api/personal/bookings', {'member_id': '$memberId'}),
            headers: _jsonHeaders,
          )
          .timeout(timeout);
      return _decodeResponse(res);
    });
  }

  Future<GymApiResponse> _safeRequest(
    Future<GymApiResponse> Function() action,
  ) async {
    try {
      final response = await action();
      if (response.isUnauthorized && onUnauthorized != null) {
        await onUnauthorized!();
      }
      return response;
    } on TimeoutException {
      return const GymApiResponse(
        statusCode: 408,
        data: null,
        error: 'Hết thời gian chờ phản hồi từ máy chủ.',
      );
    } on SocketException {
      return const GymApiResponse(
        statusCode: 0,
        data: null,
        error: 'Không có kết nối mạng hoặc không thể tới máy chủ.',
      );
    } on http.ClientException catch (e) {
      return GymApiResponse(
        statusCode: 0,
        data: null,
        error: 'Lỗi HTTP client: ${e.message}',
      );
    } catch (e) {
      return GymApiResponse(
        statusCode: 0,
        data: null,
        error: 'Lỗi không xác định: $e',
      );
    }
  }

  GymApiResponse _decodeResponse(http.Response res) {
    final rawBody = res.bodyBytes.isNotEmpty
        ? utf8.decode(res.bodyBytes, allowMalformed: true)
        : '';

    dynamic decoded;
    if (rawBody.isNotEmpty) {
      try {
        decoded = jsonDecode(rawBody);
      } catch (_) {
        decoded = rawBody;
      }
    }

    String? serverError;
    if (res.statusCode >= 400) {
      if (decoded is Map<String, dynamic>) {
        serverError = (decoded['message'] ?? decoded['error'] ?? decoded['loi'])
            ?.toString();
      }
      serverError ??= 'HTTP ${res.statusCode}';
    }

    return GymApiResponse(
      statusCode: res.statusCode,
      data: decoded,
      error: serverError,
    );
  }

  void dispose() {
    _client.close();
  }
}
