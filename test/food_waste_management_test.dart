import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/modules/auth/models/account.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:foodwastey_mobile/modules/food_waste_management/screens/food_waste_management_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const reportId = 'd1b3a297-a32e-4da6-ae73-f7405e4e536d';
const base = '/api/management/reviews/';

Map<String, dynamic> review({String reason = ''}) => {
  'report': {
    'id': reportId,
    'reported_by': 'peserta',
    'food_name': 'Pasta Sisaan',
    'food_portion': 5,
    'best_before': '2026-12-07T12:00:00+07:00',
    'location': 'Aula',
    'event': 'Acara lama',
    'event_label': 'Acara lama',
    'pickup_option': 'diantar',
    'details': 'Siap dibagikan',
    'created_at': '2026-12-06T09:00:00+07:00',
    'picture': null,
  },
  'verification_status': reason.isEmpty ? 'menunggu' : 'ditolak',
  'verification_status_display': reason.isEmpty ? 'Menunggu' : 'Ditolak',
  'handling_status': 'belum_diproses',
  'handling_status_display': 'Belum Diproses',
  'next_handling': null,
  'next_handling_label': '',
  'can_set_follow_up': false,
  'follow_up': '',
  'follow_up_display': 'Belum Ditentukan',
  'rejection_reason': reason,
  'reviewed_by': null,
  'reviewed_at': null,
  'pickup_claims': [],
};

Future<void> showModule(
  WidgetTester tester,
  MockClient client, {
  bool staff = true,
}) async {
  final api = ApiClient(client: client, baseUrl: 'http://test')..token = 'test';
  final auth = AuthService(api: api)
    ..account = Account(
      id: 1,
      username: 'user',
      email: '',
      isAdmin: staff,
      isEo: true,
    );
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: auth,
      child: const MaterialApp(home: FoodWasteManagementScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('EO cannot open management or load staff data', (tester) async {
    await showModule(
      tester,
      MockClient((_) => throw StateError('Unexpected API call')),
      staff: false,
    );
    expect(
      find.text('Halaman ini hanya untuk staf pengelola laporan.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'staff can retry, search legacy events and reject a report with a reason',
    (tester) async {
      String reason = '';
      int loads = 0;
      await showModule(
        tester,
        MockClient((request) async {
          expect(request.headers['authorization'], 'Token test');
          final path = request.url.path;
          if (path == base) {
            loads++;
            if (loads == 1) return http.Response('{}', 503);
            return http.Response(jsonEncode([review(reason: reason)]), 200);
          }
          if (path == '$base$reportId/') {
            return http.Response(jsonEncode(review(reason: reason)), 200);
          }
          expect(path, '$base$reportId/reject/');
          expect(request.method, 'POST');
          reason = jsonDecode(request.body)['reason'];
          return http.Response(
            jsonEncode({'data': review(reason: reason)}),
            200,
          );
        }),
      );
      await tester.tap(find.text('Daftar Laporan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'lain');
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada laporan yang sesuai.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'acara lama');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pasta Sisaan'));
      await tester.pumpAndSettle();
      final reject = find.text('Tolak laporan');
      await tester.scrollUntilVisible(
        reject,
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(reject), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(reject);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Tolak'))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), '  Foto buram  ');
      await tester.pump();
      await tester.tap(find.widgetWithText(TextButton, 'Tolak'));
      await tester.pumpAndSettle();
      expect(reason, 'Foto buram');
      expect(find.text('Foto buram'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(loads, 3);
      expect(find.text('Pasta Sisaan'), findsOneWidget);
      expect(find.text('Ditolak'), findsNWidgets(2));
    },
  );
}
