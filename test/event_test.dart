import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/modules/auth/models/account.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:foodwastey_mobile/modules/event_management/models/event.dart';
import 'package:foodwastey_mobile/modules/event_management/services/event_service.dart';
import 'package:foodwastey_mobile/modules/event_management/screens/event_management_screen.dart';
import 'package:foodwastey_mobile/modules/event_management/screens/event_detail_screen.dart';
import 'package:foodwastey_mobile/modules/event_management/screens/event_form_screen.dart';

Map<String, dynamic> eventJson({String date = '2030-01-01T17:30:00Z'}) => {
  'id': 7,
  'name': 'Festival Berbagi',
  'event_date': date,
  'location': 'Depok',
  'description': 'Berbagi makanan',
  'created_by': 1,
  'created_by_username': 'organizer',
  'latitude': '-6.400000',
  'longitude': '106.800000',
};
http.Response json(Object value, [int status = 200]) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json'},
);
ApiClient api(Future<http.Response> Function(http.Request) handler) =>
    ApiClient(baseUrl: 'https://test.local', client: MockClient(handler));
Widget app(AuthService auth, Widget child) => ChangeNotifierProvider.value(
  value: auth,
  child: MaterialApp(home: child),
);

void main() {
  testWidgets(
    'guest sees login prompt without fetching list, detail, or form',
    (tester) async {
      final auth = AuthService(
        api: api((_) async {
          fail('Guest must not request event data');
        }),
      );
      for (final screen in <Widget>[
        const EventManagementScreen(),
        const EventDetailScreen(eventId: 7),
        const EventFormScreen(),
      ]) {
        await tester.pumpWidget(app(auth, screen));
        await tester.pumpAndSettle();
        expect(find.text('Masuk'), findsOneWidget);
        expect(find.text('Festival Berbagi'), findsNothing);
        expect(find.text('Temukan acara berbagi'), findsNothing);
      }
    },
  );

  testWidgets('login loads events and logout removes cached event data', (
    tester,
  ) async {
    var calls = 0;
    final auth = AuthService(
      api: api((_) async {
        calls++;
        return json({
          'count': 1,
          'next': null,
          'results': [eventJson()],
        });
      }),
    );
    await tester.pumpWidget(app(auth, const EventManagementScreen()));
    await tester.pumpAndSettle();
    expect(calls, 0);
    auth.account = const Account(
      id: 1,
      username: 'participant',
      email: '',
      isAdmin: false,
      isEo: false,
    );
    auth.notifyListeners();
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Festival Berbagi'), findsOneWidget);
    auth.account = null;
    auth.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.text('Festival Berbagi'), findsNothing);
    expect(find.text('Masuk'), findsOneWidget);
    expect(calls, 1);
  });

  testWidgets(
    'superuser from API payload can open create form without EO role',
    (tester) async {
      final auth = AuthService(
        api: api((_) async => json({'count': 0, 'next': null, 'results': []})),
      );
      auth.account = Account.fromJson({
        'id': 1,
        'username': 'root',
        'email': '',
        'is_admin': true,
        'is_superuser': true,
        'is_eo': false,
      });
      await tester.pumpWidget(app(auth, const EventManagementScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buat acara'));
      await tester.pumpAndSettle();
      expect(find.byType(EventFormScreen), findsOneWidget);
    },
  );

  test('event timestamps render in WIB across midnight', () {
    final event = Event.fromJson(eventJson());
    expect(eventDateLabel(event.date), '2 Jan 2030, 00:30 WIB');
    expect(event.latitude, -6.4);
  });

  test('list sends query and page and reads pagination without following arbitrary next URLs', () async {
    final service = EventService(
      api((request) async {
        expect(request.url.path, '/api/events/');
        expect(request.url.queryParameters, {
          'q': 'Depok & Jakarta',
          'page': '2',
        });
        return json({
          'count': 13,
          'next': 'https://other.example/',
          'results': [eventJson()],
        });
      }),
    );
    final page = await service.list(query: 'Depok & Jakarta', page: 2);
    expect(page.events.single.id, 7);
    expect(page.hasNext, isTrue);
    expect(page.count, 13);
  });

  test('create, update and delete send token and correct methods', () async {
    final requests = <http.Request>[];
    final client = api((request) async {
      requests.add(request);
      expect(request.headers['authorization'], 'Token example');
      return request.method == 'DELETE'
          ? http.Response('', 204)
          : json(eventJson(), request.method == 'POST' ? 201 : 200);
    })..token = 'example';
    final service = EventService(client);
    await service.save({'name': 'Acara baru'});
    await service.save({'name': 'Nama baru'}, id: 7);
    await service.delete(7);
    expect(requests.map((r) => '${r.method} ${r.url.path}').toList(), [
      'POST /api/events/',
      'PATCH /api/events/7/',
      'DELETE /api/events/7/',
    ]);
    expect(jsonDecode(requests[1].body)['name'], 'Nama baru');
  });

  test('protected delete preserves the backend explanation', () async {
    final service = EventService(
      api((_) async => json({'detail': 'Acara sudah memiliki laporan.'}, 400)),
    );
    await expectLater(
      service.delete(7),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Acara sudah memiliki laporan.',
        ),
      ),
    );
  });

  testWidgets('participant sees events but cannot create; EO can create', (
    tester,
  ) async {
    final auth = AuthService(
      api: api(
        (_) async => json({
          'count': 1,
          'next': null,
          'results': [eventJson()],
        }),
      ),
    );
    auth.account = const Account(
      id: 1,
      username: 'peserta',
      email: '',
      isAdmin: false,
      isEo: false,
    );
    await tester.pumpWidget(app(auth, const EventManagementScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Festival Berbagi'), findsOneWidget);
    expect(find.text('Buat acara'), findsNothing);
    auth.account = const Account(
      id: 1,
      username: 'organizer',
      email: '',
      isAdmin: false,
      isEo: true,
    );
    auth.notifyListeners();
    await tester.pump();
    expect(find.text('Buat acara'), findsOneWidget);
  });

  testWidgets('editing a past event keeps the original date and coordinates', (
    tester,
  ) async {
    Map<String, dynamic>? sent;
    final original = eventJson(date: '2020-01-01T03:00:32Z');
    final auth = AuthService(
      api: api((request) async {
        expect(request.method, 'PATCH');
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return json(original);
      }),
    );
    auth.account = const Account(
      id: 1,
      username: 'organizer',
      email: '',
      isAdmin: false,
      isEo: true,
    );
    await tester.pumpWidget(
      app(auth, EventFormScreen(event: Event.fromJson(original))),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Simpan acara'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Simpan acara'));
    await tester.pumpAndSettle();
    expect(sent, isNotNull);
    expect(
      DateTime.parse(sent!['event_date'] as String),
      DateTime.parse(original['event_date'] as String),
    );
    expect(sent!['latitude'], -6.4);
  });
}
