import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/main.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:foodwastey_mobile/modules/discovery_dashboard/screens/discovery_screen.dart';
import 'package:foodwastey_mobile/modules/discovery_dashboard/screens/dashboard_screen.dart';
import 'package:foodwastey_mobile/modules/event_management/screens/event_management_screen.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/screens/report_list_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

Finder _tab(String label) => find.bySemanticsLabel(label);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'bottom navbar switches tabs and back returns to Beranda',
    (tester) async {
      final requested = <String>[];

      final api = ApiClient(
        baseUrl: 'http://test',
        client: MockClient((request) async {
          requested.add(request.url.path);

          return switch (request.url.path) {
            '/api/discovery/' => _json({
                'results': [],
              }),
            '/api/dashboard/' => _json({
                'total_laporan': 7,
                'total_porsi': 42,
                'status_verifikasi': [],
                'status_penanganan': [],
                'tindak_lanjut': [],
              }),
            '/api/reports/' => _json([]),
            _ => _json({}, 404),
          };
        }),
      );

      await tester.pumpWidget(
        FoodWasteyApp(
          authService: AuthService(api: api),
        ),
      );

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

      expect(find.byType(DiscoveryScreen), findsOneWidget);

      expect(
        find.text('Tidak ada makanan ditemukan'),
        findsOneWidget,
      );

      expect(requested, contains('/api/discovery/'));
      expect(requested, isNot(contains('/api/reports/')));
      expect(requested, isNot(contains('/api/dashboard/')));

      await tester.tap(_tab('Laporan'));
      await tester.pumpAndSettle();

      expect(find.byType(ReportListScreen), findsOneWidget);

      await tester.tap(_tab('Acara'));
      await tester.pumpAndSettle();

      expect(
        find.byType(EventManagementScreen),
        findsOneWidget,
      );

      await tester.tap(_tab('Dashboard'));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(requested, contains('/api/dashboard/'));
      expect(find.text('Total Laporan'), findsOneWidget);
      expect(find.text('Total Porsi'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(DiscoveryScreen), findsOneWidget);

      expect(
        find.text('Tidak ada makanan ditemukan'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Profil tab asks to log in, then shows the profile after login',
    (tester) async {
      final api = ApiClient(
        baseUrl: 'http://test',
        client: MockClient(
          (request) async => switch (request.url.path) {
            '/api/discovery/' => _json({
                'results': [],
              }),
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

      await tester.pumpWidget(
        FoodWasteyApp(
          authService: AuthService(api: api),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(_tab('Profil'));
      await tester.pumpAndSettle();

      expect(
        find.text('Masuk untuk melihat dan mengubah profilmu.'),
        findsOneWidget,
      );

      await tester.tap(
        find.widgetWithText(FilledButton, 'Masuk'),
      );

      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'peserta',
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'rahasia123',
      );

      await tester.tap(
        find.widgetWithText(FilledButton, 'Masuk'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Peserta Baik'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
    },
  );
}