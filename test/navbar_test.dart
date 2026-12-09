import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/main.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:foodwastey_mobile/widgets/main_shell.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

// Cari tab di bottom navbar saja (judul AppBar bisa sama, mis. "Beranda").
Finder _tab(String label) => find.descendant(
  of: find.byType(AppBottomNavBar),
  matching: find.bySemanticsLabel(label),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('bottom navbar switches tabs and back returns to Beranda', (
    tester,
  ) async {
    final requested = <String>[];
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        requested.add(request.url.path);
        return request.url.path == '/api/reports/' ? _json([]) : _json({}, 404);
      }),
    );
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();

    for (final label in [
      'Beranda',
      'Acara',
      'Laporan',
      'Dashboard',
      'Profil',
    ]) {
      expect(_tab(label), findsOneWidget);
    }
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Kelola'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // Halaman tab lain belum dibuat sebelum dibuka.
    expect(requested, isNot(contains('/api/reports/')));

    await tester.tap(_tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Dashboard'), findsOneWidget);

    await tester.tap(_tab('Laporan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Masuk untuk membuat dan melihat laporan.'),
      findsOneWidget,
    );

    await tester.tap(_tab('Acara'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Acara'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
  });

  testWidgets(
    'Staff open management from Kelola and discovery from Dashboard',
    (tester) async {
      SharedPreferences.setMockInitialValues({'auth_token': 'staff-token'});
      final api = ApiClient(
        baseUrl: 'http://test',
        client: MockClient((request) async {
          if (request.url.path == '/api/auth/me/') {
            return _json({
              'user': {'id': 1, 'username': 'staf', 'is_admin': true},
            });
          }
          return _json([], 200);
        }),
      );
      await tester.pumpWidget(
        FoodWasteyApp(authService: AuthService(api: api)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Kelola'));
      await tester.pumpAndSettle();
      expect(find.text('Manajemen Food Waste'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(_tab('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Dashboard'), findsOneWidget);
      expect(find.text('Manajemen Food Waste'), findsNothing);
    },
  );

  testWidgets('Profil tab asks to log in, then shows the profile after login', (
    tester,
  ) async {
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/api/auth/login/' => _json({
            'token': 'abc',
            'message': 'Selamat datang, peserta!',
            'user': {
              'id': 1,
              'username': 'peserta',
              'email': 'p@example.com',
              'is_admin': false,
              'is_eo': false,
            },
          }),
          '/api/auth/profile/' => _json({
            'profile': {
              'username': 'peserta',
              'display_name': 'Peserta Baik',
              'name': 'Peserta Baik',
              'city': 'Depok',
              'bio': '',
              'joined': '2026-11-01',
              'phone': '081234567890',
              'line_id': '',
            },
          }),
          _ => _json({}, 404),
        },
      ),
    );
    await tester.pumpWidget(FoodWasteyApp(authService: AuthService(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(_tab('Profil'));
    await tester.pumpAndSettle();
    expect(
      find.text('Masuk untuk melihat dan mengubah profilmu.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'peserta',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Peserta Baik'), findsOneWidget);
    expect(find.text('081234567890'), findsOneWidget);
  });
}
