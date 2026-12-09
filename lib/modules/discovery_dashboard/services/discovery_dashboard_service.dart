import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/api_client.dart';
import '../../../core/config.dart';
import '../models/discovery_report.dart';
import '../models/dashboard_data.dart';

class DiscoveryDashboardService {
  static const String baseUrl = apiBaseUrl;

  /// Memakai ApiClient bersama sehingga token, timeout, dan pesan error
  /// mengikuti aturan yang sama dengan modul lain.
  static Future<DashboardData> fetchDashboard(ApiClient api) async {
    final data = await api.get('/api/dashboard/') as Map<String, dynamic>;
    return DashboardData.fromJson(data);
  }

  static Future<List<DiscoveryReport>> fetchDiscovery(
    ApiClient api, {
    String keyword = '',
    String lokasi = '',
    String acara = '',
  }) async {
    final data = await api.get(
      '/api/discovery/',
      query: {'keyword': keyword, 'lokasi': lokasi, 'acara': acara},
    ) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>;
    return results
        .map((item) => DiscoveryReport.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<Map<String, dynamic>> startPickup(
    ApiClient api,
    String reportId,
  ) async {
    final data = await api.post('/api/discovery/pickup/$reportId/start/');

    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> uploadProof(
    ApiClient api,
    int claimId,
    Uint8List bytes,
    String fileName,
  ) async {
    if (api.token == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    if (bytes.isEmpty) {
      throw Exception('Foto wajib diunggah.');
    }

    if (bytes.length > 5 * 1024 * 1024) {
      throw Exception('Ukuran foto maksimal 5 MB.');
    }

    final uri = Uri.parse(
      '${api.baseUrl}/api/discovery/pickup/$claimId/upload/',
    );

    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Token ${api.token}';
    request.headers['Accept'] = 'application/json';

    request.files.add(
      http.MultipartFile.fromBytes('proof_photo', bytes, filename: fileName),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(streamedResponse)
        .timeout(const Duration(seconds: 30));

    dynamic data;

    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception('Respons server tidak valid (${response.statusCode}).');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data is Map &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data is Map
          ? data['error'] ?? data['detail'] ?? 'Gagal mengunggah foto.'
          : 'Gagal mengunggah foto.',
    );
  }
}
