import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../../../core/api_client.dart';
import '../../../core/config.dart';
import '../models/discovery_report.dart';
import '../models/dashboard_data.dart';

class DiscoveryDashboardService {
  static const String baseUrl = apiBaseUrl;

  static Future<DashboardData> fetchDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/dashboard/'),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      return DashboardData.fromJson(data);
    }

    throw Exception(
      'Gagal mengambil data Dashboard (${response.statusCode})',
    );
  }

  static Future<List<DiscoveryReport>> fetchDiscovery({
    String keyword = '',
    String lokasi = '',
    String acara = '',
  }) async {
    final uri = Uri.parse('$baseUrl/api/discovery/').replace(
      queryParameters: {
        'keyword': keyword,
        'lokasi': lokasi,
        'acara': acara,
      },
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      final List<dynamic> results = data['results'];

      return results
          .map((item) => DiscoveryReport.fromJson(item))
          .toList();
    }

    throw Exception(
      'Gagal mengambil data Discovery (${response.statusCode})',
    );
  }

  static Future<Map<String, dynamic>> startPickup(
    ApiClient api,
    String reportId,
  ) async {
    final data = await api.post(
      '/api/discovery/pickup/$reportId/start/',
    );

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
      http.MultipartFile.fromBytes(
        'proof_photo',
        bytes,
        filename: fileName,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(
      streamedResponse,
    ).timeout(const Duration(seconds: 30));

    dynamic data;

    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception(
        'Respons server tidak valid (${response.statusCode}).',
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data is Map &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception(
      data is Map
          ? data['error'] ??
              data['detail'] ??
              'Gagal mengunggah foto.'
          : 'Gagal mengunggah foto.',
    );
  }
}