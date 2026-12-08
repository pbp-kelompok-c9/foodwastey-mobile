import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../lib/core/api_client.dart';
import '../lib/modules/event_management/models/event.dart';
import '../lib/modules/event_management/services/event_service.dart';

void check(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<void> main() async {
  final sample = <String, dynamic>{
    'id': 7,
    'name': 'Festival Berbagi',
    'event_date': '2030-01-01T17:30:00Z',
    'location': 'Depok',
    'description': '',
    'created_by': 1,
    'created_by_username': 'organizer',
    'latitude': '-6.4',
    'longitude': '106.8',
  };
  check(
    eventDateLabel(Event.fromJson(sample).date) == '2 Jan 2030, 00:30 WIB',
    'WIB midnight conversion',
  );
  final requests = <http.Request>[];
  final client = ApiClient(
    baseUrl: 'https://test.local',
    client: MockClient((request) async {
      requests.add(request);
      check(request.headers['authorization'] == 'Token test', 'Token missing');
      if (request.method == 'DELETE') return http.Response('', 204);
      Object data = sample;
      if (request.url.path.endsWith('/locations/search/')) {
        data = {
          'results': [
            {'name': 'Depok', 'latitude': '-6.4', 'longitude': '106.8'},
          ],
        };
      } else if (request.method == 'GET' &&
          request.url.path == '/api/events/') {
        check(
          request.url.queryParameters['q'] == 'Depok & Jakarta',
          'Search query corrupted',
        );
        check(request.url.queryParameters['page'] == '2', 'Pagination missing');
        data = {
          'count': 13,
          'next': 'https://other.example/',
          'results': [sample],
        };
      }
      return http.Response(
        jsonEncode(data),
        request.method == 'POST' ? 201 : 200,
        headers: {'content-type': 'application/json'},
      );
    }),
  )..token = 'test';
  final service = EventService(client);
  final page = await service.list(query: 'Depok & Jakarta', page: 2);
  check(
    page.events.single.id == 7 && page.count == 13 && page.hasNext,
    'Pagination response',
  );
  await service.save({'name': 'Acara baru'});
  await service.save({'name': 'Nama baru'}, id: 7);
  await service.delete(7);
  final places = await service.locations('Depok');
  check(places.single['latitude'] == '-6.4', 'Location response');
  check(
    requests.map((r) => r.method).join(',') == 'GET,POST,PATCH,DELETE,GET',
    'Wrong CRUD methods',
  );
  check(jsonDecode(requests[2].body)['name'] == 'Nama baru', 'PATCH payload');
  final rejected = EventService(
    ApiClient(
      baseUrl: 'https://test.local',
      client: MockClient(
        (_) async =>
            http.Response('{"detail":"Acara sudah memiliki laporan."}', 400),
      ),
    ),
  );
  try {
    await rejected.delete(7);
    throw StateError('Protected delete accepted');
  } on ApiException catch (e) {
    check(
      e.statusCode == 400 && e.message.contains('laporan'),
      'Delete error lost',
    );
  }
  print(
    'PASS: WIB, pagination/search, token, POST/PATCH/DELETE, location JSON, protected delete.',
  );
}
