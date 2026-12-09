import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/main.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _user = {
  'id': 1,
  'username': 'peserta',
  'email': 'p@example.com',
  'is_admin': false,
  'is_eo': false,
};

Map<String, dynamic> _profile(
  String username, {
  bool contact = true,
  String city = 'Depok',
}) => {
  'username': username,
  'display_name': '',
  'name': username,
  'city': city,
  'bio': '',
  'joined': '2026-11-01',
  if (contact) ...{'phone': '081234567890', 'line_id': '${username}_line'},
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

/// Server palsu: [routes] memetakan "METHOD /path" ke handler.
ApiClient _api(
  Map<String, http.Response Function(http.Request)> routes, [
  List<http.Request>? log,
]) => ApiClient(
  baseUrl: 'http://test',
  client: MockClient((request) async {
    log?.add(request);
    final handler = routes['${request.method} ${request.url.path}'];
    return handler == null
        ? _json({'detail': 'Not found.'}, 404)
        : handler(request);
  }),
);

Future<void> _openDrawerItem(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('restore keeps token on network error and can retry', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc'});
    var online = false;
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        if (!online) throw http.ClientException('offline');
        return _json({'user': _user});
      }),
    );
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Sesi belum bisa dipulihkan'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('auth_token'),
      'abc',
    );

    online = true;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Sesi belum bisa dipulihkan'), findsNothing);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('@peserta · Peserta'), findsOneWidget);
  });

  test('401 from any module ends the session', () async {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc'});
    final auth = AuthService(
      api: _api({
        'GET /api/auth/me/': (_) => _json({'user': _user}),
        'GET /api/reports/': (_) => _json({'detail': 'Invalid token.'}, 401),
      }),
    );
    await auth.restore();
    expect(auth.isLoggedIn, isTrue);
    await expectLater(
      auth.api.get('/api/reports/'),
      throwsA(isA<ApiException>()),
    );
    expect(auth.isLoggedIn, isFalse);
    expect(auth.api.token, isNull);
    expect(
      (await SharedPreferences.getInstance()).getString('auth_token'),
      isNull,
    );
  });

  testWidgets('profile screen shows data and saves edits with PATCH', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc'});
    final log = <http.Request>[];
    final api = _api({
      'GET /api/auth/me/': (_) => _json({'user': _user}),
      'GET /api/auth/profile/': (_) => _json({'profile': _profile('peserta')}),
      'PATCH /api/auth/profile/': (request) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (body['phone'] == '0812') {
          return _json({
            'phone': ['Gunakan 8-15 digit angka, boleh diawali tanda +.'],
          }, 400);
        }
        return _json({
          'message': 'Profil berhasil diperbarui.',
          'profile': {
            ..._profile('peserta'),
            'city': body['city'],
            'name': 'peserta',
          },
        });
      },
    }, log);
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();
    await _openDrawerItem(tester, 'Profil Saya');

    expect(find.text('peserta_line'), findsOneWidget);
    expect(find.textContaining('Event Organizer'), findsNothing);

    await tester.scrollUntilVisible(find.text('Ubah profil'), 200);
    await tester.tap(find.text('Ubah profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Kota'), 'Bogor');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    final patch = log.lastWhere((r) => r.method == 'PATCH');
    expect(patch.headers['Authorization'], 'Token abc');
    expect((jsonDecode(patch.body) as Map)['city'], 'Bogor');
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Bogor'), findsOneWidget);
  });

  testWidgets('edit profile validates phone locally', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc'});
    final log = <http.Request>[];
    final api = _api({
      'GET /api/auth/me/': (_) => _json({'user': _user}),
      'GET /api/auth/profile/': (_) => _json({'profile': _profile('peserta')}),
    }, log);
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();
    await _openDrawerItem(tester, 'Profil Saya');
    await tester.scrollUntilVisible(find.text('Ubah profil'), 200);
    await tester.tap(find.text('Ubah profil'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor HP'),
      'abc',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Gunakan 8-15 digit angka, boleh diawali tanda +.'),
      findsOneWidget,
    );
    expect(log.where((r) => r.method == 'PATCH'), isEmpty);
  });

  testWidgets('delete account requires username and logs out', (tester) async {
    SharedPreferences.setMockInitialValues({'auth_token': 'abc'});
    final log = <http.Request>[];
    final api = _api({
      'GET /api/auth/me/': (_) => _json({'user': _user}),
      'GET /api/auth/profile/': (_) => _json({'profile': _profile('peserta')}),
      'POST /api/auth/delete-account/': (_) =>
          _json({'message': 'Akun berhasil dihapus.'}),
    }, log);
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();
    await _openDrawerItem(tester, 'Profil Saya');
    await tester.scrollUntilVisible(find.text('Hapus akun'), 200);
    // QC: tombol hapus akun memakai FilledButton, judul AppBar berhuruf kapital.
    expect(find.widgetWithText(FilledButton, 'Hapus akun'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Profil Saya'), findsOneWidget);
    await tester.tap(find.text('Hapus akun'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Hapus Akun'), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'salah');
    await tester.tap(find.text('Hapus akun permanen'));
    await tester.pumpAndSettle();
    expect(find.text('Username tidak cocok.'), findsOneWidget);
    expect(
      log.where((r) => r.url.path == '/api/auth/delete-account/'),
      isEmpty,
    );

    await tester.enterText(find.byType(TextFormField), 'peserta');
    await tester.tap(find.text('Hapus akun permanen'));
    await tester.pumpAndSettle();
    final request = log.lastWhere(
      (r) => r.url.path == '/api/auth/delete-account/',
    );
    expect((jsonDecode(request.body) as Map)['confirm_username'], 'peserta');
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('auth_token'),
      isNull,
    );
  });

  testWidgets('directory searches, loads more, and hides contact for guests', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final log = <http.Request>[];
    final api = _api({
      'GET /api/auth/users/': (request) {
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        final q = request.url.queryParameters['q'] ?? '';
        if (q == 'andi') {
          return _json({
            'results': [_profile('andi', contact: false)],
            'page': 1,
            'num_pages': 1,
            'count': 1,
            'cities': ['Depok'],
          });
        }
        return _json({
          'results': [_profile('user$page', contact: false)],
          'page': page,
          'num_pages': 2,
          'count': 2,
          'cities': ['Depok'],
        });
      },
      'GET /api/auth/users/andi/': (_) =>
          _json({'profile': _profile('andi', contact: false)}),
    }, log);
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();
    await _openDrawerItem(tester, 'Direktori Pengguna');

    expect(find.text('user1'), findsOneWidget);
    await tester.tap(find.text('Muat lebih banyak'));
    await tester.pumpAndSettle();
    expect(find.text('user2'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'andi');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(log.last.url.queryParameters['q'], 'andi');
    expect(find.text('user1'), findsNothing);

    await tester.tap(find.widgetWithText(ListTile, 'andi'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk untuk melihat kontak'), findsOneWidget);
    expect(find.textContaining('_line'), findsNothing);
  });
}
