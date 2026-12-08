import '../../../core/api_client.dart';
import '../models/report_review.dart';

class ManagementService {
  const ManagementService(this.api);

  final ApiClient api;
  static const _reviews = '/api/management/reviews/';

  Future<List<ReportReview>> list() async {
    final rows = await api.get(_reviews) as List;
    return rows.map((row) => ReportReview.fromJson(row)).toList();
  }

  Future<ReportReview> detail(String id) async =>
      ReportReview.fromJson(await api.get('$_reviews$id/'));

  Future<ReportReview> _action(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final result = await api.post(path, body);
    return ReportReview.fromJson(result['data']);
  }

  Future<ReportReview> accept(String id) => _action('$_reviews$id/accept/');
  Future<ReportReview> reject(String id, String reason) =>
      _action('$_reviews$id/reject/', {'reason': reason});
  Future<ReportReview> advance(String id, String next) =>
      _action('$_reviews$id/handling/', {'handling_status': next});
  Future<ReportReview> followUp(String id, String value) =>
      _action('$_reviews$id/follow-up/', {'follow_up': value});
  Future<ReportReview> decideClaim(int id, {required bool approve}) =>
      _action('/api/management/claims/$id/${approve ? 'approve' : 'reject'}/');
}
