import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/api_client.dart';
import '../models/report.dart';

// Service untuk mengambil dan mengirim data report
class ReportService extends ChangeNotifier {
  ReportService({required this.api});

  final ApiClient api;

  Future<List<Report>> getReports() async {
    final response = await api.get('/api/reports/');
    final decoded = response as List<dynamic>;
    return decoded
        .map((report) => Report.fromJson(report as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateReport(
    String id,
    Map<String, dynamic> changes,
    XFile? image,
  ) async {
    final request =
        http.MultipartRequest(
            "PATCH",
            Uri.parse('${api.baseUrl}/api/reports/$id/'),
          )
          ..headers['Accept'] = 'application/json'
          ..headers['Authorization'] = 'Token ${api.token}';

    changes.forEach((key, value) {
      request.fields[key] = value?.toString() ?? ''; // '' = null di DRF
    });

    if (image != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'picture',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );
    }

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode >= 400) {
      throw Exception('(${response.statusCode}) ${response.body}');
    }
  }

  Future<void> createReport(Map<String, dynamic> data, XFile? image) async {
    final request =
        http.MultipartRequest("POST", Uri.parse('${api.baseUrl}/api/reports/'))
          ..headers['Accept'] = 'application/json'
          ..headers['Authorization'] = 'Token ${api.token}';

    data.forEach((key, value) {
      request.fields[key] = value?.toString() ?? ''; // '' = null di DRF
    });

    if (image != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'picture',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );
    }

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode >= 400) {
      throw Exception('(${response.statusCode}) ${response.body}');
    }
  }

  Future<void> deleteReport(String id) async {
    await api.delete('/api/reports/$id/');
  }
}
