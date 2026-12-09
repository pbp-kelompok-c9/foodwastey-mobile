import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodwastey_mobile/core/api_client.dart';
import 'package:foodwastey_mobile/modules/auth/services/auth_service.dart';
import 'package:foodwastey_mobile/modules/event_management/models/event.dart';
import 'package:foodwastey_mobile/modules/event_management/services/event_service.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/models/report.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/screens/report_detail_page.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/screens/report_form_page.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/screens/report_list_screen.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/services/report_service.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/widgets/report_image.dart';
import 'package:foodwastey_mobile/modules/auth/models/account.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockReportService extends Mock implements ReportService {}

class MockEventService extends Mock implements EventService {}

class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockApiClient mockApi;
  late ReportService service;
  late MockReportService mockReportService;
  late MockEventService mockEventService;
  late MockAuthService mockAuthService;

  final dummyReport = Report(
    id: 'rep-1',
    reportedByUsername: 'budi',
    foodName: 'Soto Ayam',
    foodPortion: 20,
    bestBefore: DateTime(2026, 12, 10, 14, 30),
    location: 'Lobby Utama',
    relatedEventId: null,
    event: 'Wisuda',
    eventLabel: 'Wisuda Genap',
    pickupOption: 'diantar',
    details: 'Kuah dipisah dalam plastik',
    createdAt: DateTime(2026, 12, 9, 10, 0),
    picture: null,
  );

  final sampleReports = [
    Report(
      id: '1',
      reportedByUsername: 'budi',
      foodName: 'Nasi Goreng',
      foodPortion: 10,
      bestBefore: DateTime(2026, 12, 10, 18, 0),
      location: 'Kantin Atas',
      relatedEventId: null,
      event: 'Lomba',
      eventLabel: 'Lomba Coding',
      pickupOption: 'ambil sendiri',
      details: 'Pedas sedang',
      createdAt: DateTime(2026, 12, 9, 10, 0),
    ),
    Report(
      id: '2',
      reportedByUsername: 'budi',
      foodName: 'Es Teh Manis',
      foodPortion: 25,
      bestBefore: DateTime(2026, 12, 10, 16, 0),
      location: 'Aula',
      relatedEventId: null,
      event: 'Seminar',
      eventLabel: 'Seminar AI',
      pickupOption: 'diantar',
      details: 'Dalam cup tertutup',
      createdAt: DateTime(2026, 12, 9, 11, 0),
    ),
  ];

  setUp(() {
    mockApi = MockApiClient();
    service = ReportService(api: mockApi);
    mockReportService = MockReportService();
    mockEventService = MockEventService();
    mockAuthService = MockAuthService();

    when(() => mockAuthService.api).thenReturn(mockApi);
    when(
      () => mockEventService.list(
        query: any(named: 'query'),
        page: any(named: 'page'),
      ),
    ).thenAnswer((_) async => const EventPage(<Event>[], 0, false));
  });

  Widget createDetailSubject() {
    return ChangeNotifierProvider<ReportService>.value(
      value: mockReportService,
      child: MaterialApp(home: ReportDetailPage(report: dummyReport)),
    );
  }

  Widget createFormSubject({Report? report}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ReportService>.value(value: mockReportService),
        Provider<EventService>.value(value: mockEventService), // pakai Provider biasa
      ],
      child: MaterialApp(home: ReportFormPage(report: report)),
    );
  }

  Widget createListSubject() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>.value(value: mockAuthService),
        ChangeNotifierProvider<ReportService>.value(value: mockReportService),
      ],
      child: const MaterialApp(home: ReportListScreen()),
    );
  }

  group('Report Model Test', () {
    test('fromJson mem-parsing data lengkap dengan benar', () {
      final json = {
        'id': 'rep-123',
        'reported_by_username': 'budi',
        'food_name': 'Nasi Kotak',
        'food_portion': 15,
        'best_before': '2026-12-10T10:00:00Z',
        'location': 'Gedung A Lt. 2',
        'related_event': 42,
        'event': 'Seminar Nasional',
        'event_label': 'Seminar Nasional (2026)',
        'pickup_option': 'ambil sendiri',
        'details': 'Masih hangat, belum tersentuh',
        'created_at': '2026-12-09T07:00:00Z',
        'picture': '/media/reports/nasi.jpg',
      };

      final report = Report.fromJson(json);

      expect(report.id, 'rep-123');
      expect(report.reportedByUsername, 'budi');
      expect(report.foodName, 'Nasi Kotak');
      expect(report.foodPortion, 15);
      expect(
        report.bestBefore,
        DateTime.parse('2026-12-10T10:00:00Z').toLocal(),
      );
      expect(report.location, 'Gedung A Lt. 2');
      expect(report.relatedEventId, '42');
      expect(report.event, 'Seminar Nasional');
      expect(report.eventLabel, 'Seminar Nasional (2026)');
      expect(report.pickupOption, 'ambil sendiri');
      expect(report.details, 'Masih hangat, belum tersentuh');
      expect(report.picture, '/media/reports/nasi.jpg');
    });

    test(
      'fromJson menangani field opsional null (related_event & picture)',
      () {
        final json = {
          'id': 'rep-124',
          'reported_by_username': 'ani',
          'food_name': 'Roti Manis',
          'food_portion': 5,
          'best_before': '2026-12-10T12:00:00Z',
          'location': 'Kantin',
          'related_event': null,
          'event': 'Rapat Divisi',
          'event_label': 'Rapat Divisi',
          'pickup_option': 'diantar',
          'details': 'Sisa konsumsi rapat',
          'created_at': '2026-12-09T08:00:00Z',
          'picture': null,
        };

        final report = Report.fromJson(json);

        expect(report.relatedEventId, isNull);
        expect(report.picture, isNull);
      },
    );
  });

  group('ReportService Test', () {
    test('getReports mengembalikan list Report saat API sukses', () async {
      when(() => mockApi.get('/api/reports/')).thenAnswer(
        (_) async => [
          {
            'id': '1',
            'reported_by_username': 'user1',
            'food_name': 'Ayam Geprek',
            'food_portion': 10,
            'best_before': '2026-12-10T15:00:00Z',
            'location': 'Aula',
            'related_event': null,
            'event': 'Workshop',
            'event_label': 'Workshop',
            'pickup_option': 'ambil sendiri',
            'details': 'Aman dikonsumsi',
            'created_at': '2026-12-09T05:00:00Z',
            'picture': null,
          },
        ],
      );

      final reports = await service.getReports();

      expect(reports.length, 1);
      expect(reports.first.foodName, 'Ayam Geprek');
      verify(() => mockApi.get('/api/reports/')).called(1);
    });

    test(
      'deleteReport memanggil endpoint DELETE dengan id yang sesuai',
      () async {
        when(() => mockApi.delete('/api/reports/99/'))
            .thenAnswer((_) async => {});

        await service.deleteReport('99');

        verify(() => mockApi.delete('/api/reports/99/')).called(1);
      },
    );
  });

  group('ReportImage Widget Test', () {
    testWidgets('menampilkan teks fallback jika picture null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ReportImage(picture: null))),
      );

      expect(find.text('Tidak ada foto'), findsOneWidget);
    });

    testWidgets('menampilkan teks fallback jika picture string kosong', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ReportImage(picture: '')),
        ),
      );

      expect(find.text('Tidak ada foto'), findsOneWidget);
    });
  });

  group('ReportDetailPage Widget Test', () {
    testWidgets('menampilkan seluruh informasi detail laporan', (tester) async {
      await tester.pumpWidget(createDetailSubject());

      expect(find.text('Detail Laporan'), findsOneWidget);
      expect(find.text('Soto Ayam'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('14:30, 10/12/2026'), findsOneWidget);
      expect(find.text('Lobby Utama'), findsOneWidget);
      expect(find.text('Wisuda Genap'), findsOneWidget);
      expect(find.text('diantar'), findsOneWidget);
      expect(find.text('Kuah dipisah dalam plastik'), findsOneWidget);
    });

    testWidgets(
      'menampilkan dialog konfirmasi hapus dan memanggil deleteReport saat dikonfirmasi',
      (tester) async {
        when(() => mockReportService.deleteReport('rep-1'))
            .thenAnswer((_) async {});

        await tester.pumpWidget(createDetailSubject());

        await tester.ensureVisible(find.text('Hapus'));
        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Laporan?'), findsOneWidget);
        expect(find.text('"Soto Ayam" akan dihapus permanen.'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
        await tester.pumpAndSettle();

        verify(() => mockReportService.deleteReport('rep-1')).called(1);
      },
    );
  });

  group('ReportFormPage Widget Test', () {
    testWidgets(
      'mode tambah baru: menampilkan judul Laporan Baru dan validasi field kosong',
      (tester) async {
        await tester.pumpWidget(createFormSubject());
        await tester.pumpAndSettle();

        expect(find.text('Laporan Baru'), findsOneWidget);

        final submitBtn = find.widgetWithText(FilledButton, 'Buat Laporan');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Jenis makanan wajib diisi maksimal 255 karakter.'),
          findsOneWidget,
        );
        expect(find.text('Jumlah porsi makanan wajib diisi.'), findsOneWidget);
        expect(
          find.text(
            'Lokasi spesifik makanan wajib diisi maksimal 255 karakter.',
          ),
          findsOneWidget,
        );
        expect(find.text('Deskripsi tambahan wajib diisi.'), findsOneWidget);
      },
    );

    testWidgets(
      'validasi porsi lebih dari 1000 menampilkan pesan error batas maksimal',
      (tester) async {
        await tester.pumpWidget(createFormSubject());
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Porsi'),
          '1500',
        );

        final submitBtn = find.widgetWithText(FilledButton, 'Buat Laporan');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Maksimal 1000. Silakan buat laporan terpisah.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('mode edit: mengisi otomatis nilai awal dari report', (
      tester,
    ) async {
      final existingReport = Report(
        id: 'rep-55',
        reportedByUsername: 'citra',
        foodName: 'Gado-gado',
        foodPortion: 12,
        bestBefore: DateTime(2026, 12, 12, 12, 0),
        location: 'Taman Fakultas',
        relatedEventId: null,
        event: 'Bazar',
        eventLabel: 'Bazar',
        pickupOption: 'ambil sendiri',
        details: 'Bumbu kacang terpisah',
        createdAt: DateTime(2026, 12, 9, 9, 0),
      );

      await tester.pumpWidget(createFormSubject(report: existingReport));
      await tester.pumpAndSettle();

      expect(find.text('Edit Laporan'), findsOneWidget);
      expect(find.text('Gado-gado'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Taman Fakultas'), findsOneWidget);
      expect(find.text('Bumbu kacang terpisah'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Simpan Perubahan'),
        findsOneWidget,
      );
    });
  });

  group('ReportListScreen Widget Test', () {
    testWidgets(
      'menampilkan ajakan Masuk dan menyembunyikan FAB jika user belum login',
      (tester) async {
        when(() => mockApi.token).thenReturn(null);
        when(() => mockAuthService.account).thenReturn(null);

        await tester.pumpWidget(createListSubject());
        await tester.pumpAndSettle();

        expect(
          find.text('Masuk untuk membuat dan melihat laporan.'),
          findsOneWidget,
        );
        expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);
      },
    );

    testWidgets(
      'menampilkan daftar laporan dan memfilter berdasarkan pencarian saat sudah login',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        when(() => mockApi.token).thenReturn('valid-token');
        when(() => mockAuthService.account).thenReturn(
          Account(
            id: 1,
            username: 'budi',
            email: 'burhan@django.com',
            isAdmin: true,
            isEo: true,
          ),
        );
        when(() => mockReportService.getReports())
            .thenAnswer((_) async => sampleReports);

        await tester.pumpWidget(createListSubject());
        await tester.pumpAndSettle();

        expect(find.text('Nasi Goreng'), findsOneWidget);
        expect(find.text('Es Teh Manis'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Nasi');
        await tester.pumpAndSettle();

        expect(find.text('Nasi Goreng'), findsOneWidget);
        expect(find.text('Es Teh Manis'), findsNothing);

        await tester.enterText(find.byType(TextField), 'Sate');
        await tester.pumpAndSettle();

        expect(find.text('Tidak ada laporan yang sesuai.'), findsOneWidget);
      },
    );

    testWidgets(
      'menampilkan pesan error dan tombol Muat ulang saat getReports gagal',
      (tester) async {
        when(() => mockApi.token).thenReturn('valid-token');
        when(() => mockAuthService.account).thenReturn(
          Account(
            id: 1,
            username: 'budi',
            email: 'burhan@django.com',
            isAdmin: true,
            isEo: true,
          ),
        );
        when(() => mockReportService.getReports())
            .thenAnswer((_) async => throw Exception('Koneksi terputus'));

        await tester.pumpWidget(createListSubject());
        await tester.pumpAndSettle();

        expect(find.textContaining('Gagal memuat laporan:'), findsOneWidget);
        expect(find.text('Muat ulang'), findsOneWidget);
      },
    );
  });
}
