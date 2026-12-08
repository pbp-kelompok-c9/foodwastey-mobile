import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme.dart';
import '../../auth/screens/profile_screen.dart';
import '../../auth/screens/user_list_screen.dart';
import '../../auth/services/auth_service.dart';
import '../../event_management/screens/event_management_screen.dart';
import '../../food_waste_reporting/screens/report_list_screen.dart';
import '../models/report_review.dart';
import '../services/management_service.dart';
import '../widgets/management_widgets.dart';
import 'review_detail_screen.dart';

enum _Page {
  overview('Ringkasan', 'Pantau antrean dan hasil verifikasi laporan.'),
  reports('Daftar Laporan', 'Periksa laporan dan tentukan penanganan makanan.'),
  claims('Klaim & Ambil', 'Periksa bukti dan konfirmasi pengambilan.'),
  places('Lokasi & Event', 'Temukan laporan dari lokasi atau acara.'),
  history('Riwayat', 'Lihat keputusan dan tindak lanjut laporan.'),
  users('Pengguna', 'Buka direktori pengguna FoodWastey.');

  const _Page(this.title, this.description);
  final String title, description;
}

class FoodWasteManagementScreen extends StatelessWidget {
  const FoodWasteManagementScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const StaffOnly(child: _ManagementHome());
}

class _ManagementHome extends StatefulWidget {
  const _ManagementHome();
  @override
  State<_ManagementHome> createState() => _ManagementHomeState();
}

class _ManagementHomeState extends State<_ManagementHome> {
  late final service = ManagementService(context.read<AuthService>().api);
  Future<List<ReportReview>>? data;
  final scroll = ScrollController();
  final search = TextEditingController();
  _Page? page;
  String filter = '', handling = '';
  String? location, event;

  @override
  void dispose() {
    scroll.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    final future = service.list();
    setState(() {
      data = future;
    });
    try {
      await future;
    } catch (_) {
      /* FutureBuilder displays the error. */
    }
  }

  void select(
    _Page? next, {
    String status = '',
    String? atLocation,
    String? atEvent,
  }) {
    if (next == _Page.users) {
      open(const UserListScreen());
      return;
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      page = next;
      search.clear();
      filter = status;
      handling = '';
      location = atLocation;
      event = atEvent;
    });
    if (next != null && data == null) refresh();
  }

  Future<void> open(Widget screen) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => screen));

  Future<void> detail(ReportReview item, {int? claimId}) async {
    await open(ReviewDetailScreen(item.id, claimId: claimId));
    if (mounted) await refresh();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: page == null,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) select(null);
    },
    child: Scaffold(
      appBar: AppBar(
        toolbarHeight: (83 - MediaQuery.paddingOf(context).top).clamp(
          56.0,
          83.0,
        ),
        leading: page == null
            ? null
            : BackButton(onPressed: () => select(null)),
        title: Text(
          page?.title ?? 'Manajemen',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: _bottomBar(),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: page == null
                ? _landing()
                : FutureBuilder<List<ReportReview>>(
                    future: data,
                    builder: (context, snapshot) {
                      final done =
                          snapshot.connectionState == ConnectionState.done;
                      return RefreshIndicator(
                        onRefresh: refresh,
                        child: ListView(
                          key: ValueKey(page),
                          controller: scroll,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          children: [
                            _tabs(),
                            const SizedBox(height: 16),
                            if (!done)
                              const Center(child: CircularProgressIndicator())
                            else if (snapshot.hasError)
                              LoadError(snapshot.error!, refresh)
                            else
                              ..._content(snapshot.requireData),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    ),
  );

  Widget _landing() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
    children: [
      const Text(
        'Manajemen Food Waste',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        'Kelola laporan, klaim, lokasi, dan pengguna FoodWastey dari satu tempat.',
        style: TextStyle(fontSize: 16, color: mutedInk),
      ),
      const SizedBox(height: 28),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 280 ? 1 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
          return Wrap(
            spacing: 10,
            runSpacing: 16,
            children: [
              for (final target in _Page.values)
                SizedBox(
                  width: width,
                  child: ManagementPanel(
                    onTap: () => select(target),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 150),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            (target.index + 1).toString().padLeft(2, '0'),
                            style: const TextStyle(
                              color: AppColors.accentDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            target.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            target.description,
                            style: const TextStyle(
                              fontSize: 13,
                              color: mutedInk,
                            ),
                          ),
                          Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.accentLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Buka  ›',
                              style: TextStyle(
                                color: AppColors.accentDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  Widget _tabs() => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth < 300 ? 2 : 3;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final target in _Page.values)
            SizedBox(
              width: (c.maxWidth - (columns - 1) * 8) / columns,
              child: Material(
                color: page == target
                    ? AppColors.accentDark
                    : AppColors.accentLight,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => select(target),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 3,
                    ),
                    child: Text(
                      target.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: page == target
                            ? Colors.white
                            : AppColors.inkDarker,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _bottomBar() {
    final destinations = <(String, Widget, VoidCallback)>[
      (
        'Beranda',
        const Icon(Icons.home_outlined),
        () => Navigator.of(context).popUntil((r) => r.isFirst),
      ),
      (
        'Acara',
        const Icon(Icons.map_outlined),
        () => open(const EventManagementScreen()),
      ),
      (
        'Laporan',
        Image.asset('assets/management/report.png', width: 30, height: 35),
        () => open(const ReportListScreen()),
      ),
      ('Dashboard', const Icon(Icons.bar_chart_rounded), () => select(null)),
      (
        'Profil',
        const Icon(Icons.account_circle),
        () => open(const ProfileScreen()),
      ),
    ];
    return Material(
      color: AppColors.accentDark,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (label, icon, navigate) in destinations)
                Flexible(
                  child: Semantics(
                    selected: label == 'Dashboard',
                    button: true,
                    child: Material(
                      color: label == 'Dashboard'
                          ? AppColors.accentLightActive
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        onTap: navigate,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 65),
                          width: 64,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme(
                                data: const IconThemeData(
                                  size: 35,
                                  color: AppColors.inkDarker,
                                ),
                                child: icon,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.inkDarker,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(List<ReportReview> rows) => switch (page) {
    _Page.overview => _summary(rows),
    _Page.reports => _reports(rows),
    _Page.claims => _claims(rows),
    _Page.places => _places(rows),
    _Page.history => _history(rows),
    _ => [],
  };

  Widget heading(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 6),
    child: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
    ),
  );

  Widget rowCard(ReportReview row, {String? subtitle, PickupClaim? claim}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: ManagementPanel(
          onTap: () => detail(row, claimId: claim?.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      row.report.foodName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: StatusBadge(
                      claim?.label ?? row.verificationLabel,
                      claim?.status ?? row.verification,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle ??
                    '${row.report.foodPortion} porsi · ${row.report.location}',
                style: const TextStyle(fontSize: 13, color: mutedInk),
              ),
              if (claim == null && page == _Page.reports) ...[
                Text(
                  'Batas konsumsi · ${localDate(row.report.bestBefore)}',
                  style: const TextStyle(fontSize: 13, color: mutedInk),
                ),
                if (row.accepted) Text(row.handlingLabel),
              ],
            ],
          ),
        ),
      );

  List<Widget> _summary(List<ReportReview> rows) {
    final pending = rows.where((r) => r.pending).toList()
      ..sort((a, b) => a.report.createdAt.compareTo(b.report.createdAt));
    final stats = {
      'Total Laporan': rows.length,
      'Menunggu Verifikasi': pending.length,
      'Diterima': rows.where((r) => r.accepted).length,
      'Ditolak': rows.where((r) => r.verification == 'ditolak').length,
    };
    final newest = [...rows]
      ..sort((a, b) => b.report.createdAt.compareTo(a.report.createdAt));
    return [
      LayoutBuilder(
        builder: (context, c) => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final entry in stats.entries)
              SizedBox(
                width: (c.maxWidth - 10) / 2,
                child: ManagementPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.key, style: const TextStyle(fontSize: 13)),
                      Text(
                        '${entry.value}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      heading('Antrean verifikasi'),
      if (pending.isEmpty) const Text('Semua laporan sudah diperiksa.'),
      ...pending.take(5).map((r) => rowCard(r)),
      TextButton(
        onPressed: () => select(_Page.reports, status: 'menunggu'),
        child: const Text('Lihat antrean'),
      ),
      heading('Laporan terbaru'),
      if (newest.isEmpty) const Text('Belum ada laporan.'),
      ...newest.take(5).map((r) => rowCard(r)),
    ];
  }

  List<Widget> _reports(List<ReportReview> rows) {
    final term = search.text.trim().toLowerCase();
    final matches =
        rows
            .where(
              (r) =>
                  (filter.isEmpty || r.verification == filter) &&
                  (handling.isEmpty || r.handling == handling) &&
                  (location == null || r.report.location == location) &&
                  (event == null || r.report.eventLabel == event) &&
                  [
                    r.id,
                    r.report.foodName,
                    r.report.location,
                    r.report.eventLabel,
                  ].any((s) => s.toLowerCase().contains(term)),
            )
            .toList()
          ..sort(
            (a, b) => filter == 'menunggu'
                ? a.report.createdAt.compareTo(b.report.createdAt)
                : b.report.createdAt.compareTo(a.report.createdAt),
          );
    return [
      TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Cari makanan, lokasi, event, atau ID',
        ),
      ),
      if (location != null || event != null)
        Align(
          alignment: Alignment.centerLeft,
          child: InputChip(
            label: Text(location ?? event!),
            onDeleted: () => setState(() {
              location = null;
              event = null;
            }),
          ),
        ),
      Wrap(
        spacing: 6,
        children: [
          for (final e in const {
            '': 'Semua',
            'menunggu': 'Menunggu',
            'diterima': 'Diterima',
            'ditolak': 'Ditolak',
          }.entries)
            ChoiceChip(
              label: Text(
                e.value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: filter == e.key
                      ? Colors.white
                      : AppColors.accentDarkDeep,
                ),
              ),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              labelPadding: EdgeInsets.zero,
              selectedColor: AppColors.accentDark,
              backgroundColor: AppColors.accentLight,
              side: BorderSide.none,
              selected: filter == e.key,
              onSelected: (_) => setState(() {
                filter = e.key;
                handling = '';
              }),
            ),
        ],
      ),
      if (filter == 'diterima')
        DropdownButtonFormField<String>(
          initialValue: handling,
          decoration: const InputDecoration(labelText: 'Status penanganan'),
          items: [
            for (final e in const {
              '': 'Semua penanganan',
              'menunggu_penjemputan': 'Menunggu Penjemputan',
              'sudah_diperiksa': 'Sudah Diperiksa',
              'selesai': 'Selesai',
            }.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => setState(() => handling = v ?? ''),
        ),
      const SizedBox(height: 10),
      if (matches.isEmpty) const Text('Tidak ada laporan yang sesuai.'),
      ...matches.map((r) => rowCard(r)),
    ];
  }

  List<Widget> _claims(List<ReportReview> rows) {
    final claims = [
      for (final r in rows)
        for (final c in r.claims) (r, c),
    ];
    claims.sort((a, b) {
      final byReview = (a.$2.status == 'REVIEW' ? 0 : 1).compareTo(
        b.$2.status == 'REVIEW' ? 0 : 1,
      );
      return byReview != 0 ? byReview : b.$2.created.compareTo(a.$2.created);
    });
    return [
      heading('Antrean klaim'),
      if (claims.isEmpty) const Text('Belum ada klaim pengambilan.'),
      for (final (r, c) in claims)
        rowCard(
          r,
          claim: c,
          subtitle: '${r.report.foodPortion} porsi · ${c.user} · #${c.id}',
        ),
    ];
  }

  List<Widget> _places(List<ReportReview> rows) {
    List<Widget> group(bool locations) {
      final counts = <String, int>{};
      for (final r in rows) {
        final name = locations ? r.report.location : r.report.eventLabel;
        if (name.isNotEmpty) {
          counts.update(name, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      return [
        heading(locations ? 'Lokasi' : 'Event'),
        if (counts.isEmpty) const Text('Belum ada data.'),
        for (final name in counts.keys.toList()..sort())
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ManagementPanel(
              onTap: () => select(
                _Page.reports,
                atLocation: locations ? name : null,
                atEvent: locations ? null : name,
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(name),
                subtitle: Text('${counts[name]} laporan'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
      ];
    }

    return [...group(true), ...group(false)];
  }

  List<Widget> _history(List<ReportReview> rows) {
    final reviewed = rows.where((r) => !r.pending).toList()
      ..sort(
        (a, b) => (b.reviewedAt ?? b.report.createdAt).compareTo(
          a.reviewedAt ?? a.report.createdAt,
        ),
      );
    return [
      heading('Riwayat verifikasi'),
      if (reviewed.isEmpty) const Text('Belum ada keputusan verifikasi.'),
      for (final r in reviewed)
        rowCard(
          r,
          subtitle: [
            if (r.reviewedAt != null) localDate(r.reviewedAt!),
            if (r.reviewer != null) r.reviewer!,
            if (r.accepted) r.handlingLabel,
            if (r.followUp.isNotEmpty) r.followUpLabel,
          ].join(' · '),
        ),
    ];
  }
}
