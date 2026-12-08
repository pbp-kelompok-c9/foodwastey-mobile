import '../../../core/api_client.dart';
import '../models/event.dart';

class EventPage {
  const EventPage(this.events, this.count, this.hasNext);
  final List<Event> events;
  final int count;
  final bool hasNext;
}

class EventService {
  EventService(this.api);
  final ApiClient api;
  static const path = '/api/events/';
  Future<EventPage> list({String query = '', int page = 1}) async {
    final data = await api.get(
      path,
      query: {'q': query, 'page': '$page'},
    ) as Map<String, dynamic>;
    return EventPage(
      (data['results'] as List)
          .map((row) => Event.fromJson(row as Map<String, dynamic>))
          .toList(),
      data['count'] as int,
      data['next'] != null,
    );
  }

  Future<Event> detail(int id) async =>
      Event.fromJson(await api.get('$path$id/') as Map<String, dynamic>);
  Future<Event> save(Map<String, dynamic> values, {int? id}) async =>
      Event.fromJson(
        (id == null
                ? await api.post(path, values)
                : await api.patch('$path$id/', values))
            as Map<String, dynamic>,
      );
  Future<void> delete(int id) async {
    await api.delete('$path$id/');
  }

  Future<List<Map<String, dynamic>>> locations(String query) async {
    final data = await api.get(
      '${path}locations/search/',
      query: {'q': query},
    ) as Map<String, dynamic>;
    return (data['results'] as List).cast<Map<String, dynamic>>();
  }
}
