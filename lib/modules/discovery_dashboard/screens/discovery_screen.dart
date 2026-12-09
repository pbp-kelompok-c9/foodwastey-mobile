import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/theme.dart';
import '../../../widgets/app_drawer.dart';
import '../../auth/widgets/auth_widgets.dart';
import '../../food_waste_reporting/widgets/report_image.dart';
import '../../auth/services/auth_service.dart';
import '../models/discovery_report.dart';
import '../services/discovery_dashboard_service.dart';
import '../widgets/pickup_dialog.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final TextEditingController searchController = TextEditingController();

  late Future<List<DiscoveryReport>> discoveryFuture;

  bool pickupInProgress = false;

  @override
  void initState() {
    super.initState();
    discoveryFuture = DiscoveryDashboardService.fetchDiscovery(
      context.read<AuthService>().api,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshDiscovery() async {
    setState(() {
      discoveryFuture = DiscoveryDashboardService.fetchDiscovery(
        context.read<AuthService>().api,
        keyword: searchController.text.trim(),
      );
    });

    try {
      await discoveryFuture;
    } catch (_) {}
  }

  Future<void> startPickup(DiscoveryReport report) async {
    final auth = context.read<AuthService>();

    if (!auth.isLoggedIn || auth.api.token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu.')),
      );
      return;
    }

    if (pickupInProgress) return;

    setState(() {
      pickupInProgress = true;
    });

    try {
      final data = await DiscoveryDashboardService.startPickup(
        auth.api,
        report.id,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return PickupDialog(
            foodName: report.foodName,
            claimId: int.parse(data['claim_id'].toString()),
            expiredAt: DateTime.parse(data['expired_at']),
            serverNow: DateTime.parse(data['server_now']),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      final message = e is ApiException
          ? e.field('error') ?? e.message
          : e.toString();

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() {
          pickupInProgress = false;
        });

        await refreshDiscovery();
      }
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return Colors.green;
      case 'DIPESAN':
        return Colors.orange;
      case 'MENUNGGU VERIFIKASI':
        return Colors.blue;
      case 'EXPIRED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String formatDate(DateTime date) {
    final local = date.toLocal();

    return '${local.day}/${local.month}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  Widget infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accentDark),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget foodCard(DiscoveryReport report) {
    final color = statusColor(report.status);

    return Card(
      key: ValueKey(report.id),
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Opacity(
        opacity: report.canClaim ? 1 : 0.6,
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
                  height: 160,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report.foodName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.inkDarker,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      report.status,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              infoRow(Icons.food_bank, '${report.foodPortion} porsi'),
              infoRow(Icons.warning, formatDate(report.bestBefore)),
              infoRow(Icons.location_pin, report.location),
              infoRow(Icons.map_outlined, report.event),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 12),
                title: const Text('Lihat Detail'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      report.details.isEmpty
                          ? 'Tidak ada detail tambahan.'
                          : report.details,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: report.canClaim && !pickupInProgress
                      ? () => startPickup(report)
                      : null,
                  child: const Text('Ambil'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SessionRestoreBanner(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Discovery',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text('Temukan makanan yang tersedia'),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => refreshDiscovery(),
                  decoration: InputDecoration(
                    hintText: 'Cari makanan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: refreshDiscovery,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<DiscoveryReport>>(
              future: discoveryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text('Gagal memuat data Discovery'),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: refreshDiscovery,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final reports = snapshot.data!;

                return RefreshIndicator(
                  onRefresh: refreshDiscovery,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (reports.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text('Tidak ada makanan ditemukan'),
                          ),
                        ),
                      ...reports.map(foodCard),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
