import 'package:flutter/material.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/screens/report_form_page.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/services/report_service.dart';
import 'package:provider/provider.dart';

import '../../../core/theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/services/auth_service.dart';
import '../models/report.dart';
import '../widgets/report_image.dart';
import 'report_detail_page.dart';

class ReportListScreen extends StatefulWidget {
  const ReportListScreen({super.key});
  static const routeName = '/reporting';

  @override
  State<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends State<ReportListScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
  }

  Future<void> _reload() async {
    final future = context.read<ReportService>().getReports();
    setState(() {
      _future = future;
    });
    await future;
  }

  Future<List<Report>>? _future;
  bool? _wasLoggedIn;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = Provider.of<AuthService>(context);
    final loggedIn = auth.api.token != null;

    if (_wasLoggedIn != loggedIn) {
      _wasLoggedIn = loggedIn;
      _future = loggedIn
          ? context.read<ReportService>().getReports()
          : Future.value(<Report>[]);
    }
  }

  void _login() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthService>().account;
    final canCreate = account != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Anda')),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () async {
                final changed = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportFormPage()),
                );
                if (changed == true) _reload();
              },
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan'),
            )
          : null,
      body: !canCreate
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Masuk untuk membuat dan melihat laporan.'),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _login, child: const Text('Masuk')),
                  ],
                ),
              ),
            )
          : FutureBuilder<List<Report>>(
              future: _future,
              builder: (context, snapshot) {
                // circular progress indicator apabila sedang menunggu
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // tombol retry untuk error
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Gagal memuat laporan: ${snapshot.error}",
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _reload,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Muat ulang'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final all = snapshot.data ?? const <Report>[];
                final reports = all
                    .where(
                      (report) => report.foodName.toLowerCase().contains(
                        _query.toLowerCase(),
                      ),
                    )
                    .toList();

                // default (memuat laporan)
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // search bar fixed position
                      PinnedHeaderSliver(
                        child: ColoredBox(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Laporan yang anda buat",
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight(900),
                                  ),
                                ),
                                Text(
                                  "Laporkan sisa makanan yang Anda sendiri temukan pada acara.",
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SearchHeaderDelegate(
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      // jika hasil fetching laporan kosong (user belum pernah membuat laporan)
                      if (reports.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: _query.isNotEmpty
                                ? const Text('Tidak ada laporan yang sesuai.')
                                : const Text('Anda belum membuat laporan.'),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 300,
                                  mainAxisExtent: 300,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _ReportCard(
                                report: reports[index],
                                onChanged: _reload,
                              ),
                              childCount: reports.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Report report;
  const _ReportCard({required this.report, this.onChanged});
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => ReportDetailPage(report: report)),
          );
          if (changed == true) onChanged?.call();
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.accentDark, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: ReportImage(
                  picture: report.picture,
                  width: double.infinity,
                  height: 150,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                report.foodName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight(900), fontSize: 16),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.food_bank, size: 16),
                  Flexible(
                    child: Text(
                      " ${report.foodPortion} porsi ",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.warning, size: 16),
                  Flexible(
                    child: Text(
                      " ${report.bestBefore.day}/${report.bestBefore.month}/${report.bestBefore.year}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.location_pin, size: 16),
                  Expanded(
                    child: Text(
                      " ${report.location}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.map_outlined, size: 16),
                  Expanded(
                    child: Text(
                      " ${report.eventLabel}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final ValueChanged<String> onChanged;
  _SearchHeaderDelegate({required this.onChanged});

  @override
  double get minExtent => 72;
  @override
  double get maxExtent => 72;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.all(12),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Cari laporan berdasarkan nama makanan...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchHeaderDelegate oldDelegate) => false;
}
