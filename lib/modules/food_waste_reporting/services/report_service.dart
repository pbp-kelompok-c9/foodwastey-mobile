import 'package:flutter/foundation.dart';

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

  Future<void> updateReport(String id, Map<String, dynamic> changes) async {
    await api.patch('/api/reports/$id/', changes);
  }

  Future<void> createReport(Map<String, dynamic> data) async {
    await api.post('/api/reports/', data);
  }

  Future<void> deleteReport(String id) async {
    await api.delete('/api/reports/$id/');
  }
}
