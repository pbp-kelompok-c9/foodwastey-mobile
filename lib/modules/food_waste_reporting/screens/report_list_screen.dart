import 'package:flutter/material.dart';
import 'package:foodwastey_mobile/modules/food_waste_reporting/services/report_service.dart';
import 'package:foodwastey_mobile/widgets/app_drawer.dart';
import 'package:provider/provider.dart';
import '../models/report.dart';


class ReportListScreen extends StatefulWidget {
  const ReportListScreen({super.key});
  static const routeName = '/reporting';

  @override
  State<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends State<ReportListScreen> {
  late Future <List<Report>> _reportsFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _reportsFuture = context.read<ReportService>().getReports();
  }

  Future<void> _reload() async {
    final future = context.read<ReportService>().getReports();
    setState(() {
      _reportsFuture = future;
    });
    await future;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Anda')),
      drawer: const AppDrawer(),
      body: FutureBuilder<List<Report>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          // circular progress indicator apabila sedang menunggu
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // tombol retry untuk error
          if(snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // user yang blm terautentikasi akan menghasilkan 403 error ketika mengakses API DRF
                    snapshot.error == 403 ? Text("Gagal memuat laporan: ${snapshot.error}", textAlign: TextAlign.center) : Text("Masuk untuk membuat laporan.", textAlign: TextAlign.center),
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
                          .where((report) => report.foodName.toLowerCase().contains(_query.toLowerCase()))
                          .toList();

          // default (memuat laporan)
          return RefreshIndicator(
            onRefresh: _reload, 
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // search bar fixed position
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SearchHeaderDelegate(onChanged: (v) => setState(() => _query = v)),
                ),
                // jika hasil fetching laporan kosong (user belum pernah membuat laporan)
                if(reports.isEmpty) 
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: _query.isNotEmpty ? const Text('Tidak ada laporan yang sesuai.') : const Text('Anda belum membuat laporan.')),
                  )
                else 
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _ReportCard(report: reports[index]),
                        childCount: reports.length,
                      ),
                    ),
                  )
              ],
            ),
          );
        }
      )
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Report report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // untuk membuka detail nanti
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Center(child: Icon(Icons.fastfood, size: 48)),
              ),
              Text(
                report.foodName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight(900), fontSize: 16),
              ),
              Row(
                children: [
                  const Icon(Icons.food_bank, size: 16),
                  Text("${report.foodPortion} porsi "),
                  const Icon(Icons.warning, size: 16),
                  Text("${report.bestBefore.day}/${report.bestBefore.month}/${report.bestBefore.year}"),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_pin, size: 16),
                  Expanded(
                    child: Text(
                      report.location,
                      maxLines: 2,
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ]
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.map_outlined, size: 16),
                  Expanded(
                    child: Text(
                      report.eventLabel,
                      maxLines: 2,
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ]
              ),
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
      BuildContext context, double shrinkOffset, bool overlapsContent) {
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