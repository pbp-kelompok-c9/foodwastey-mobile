import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/services/auth_service.dart';
import '../models/dashboard_data.dart';
import '../services/discovery_dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardData> dashboardFuture;

@override
  void initState() {
  super.initState();
  dashboardFuture = DiscoveryDashboardService.fetchDashboard(
    context.read<AuthService>().api,
  );
}

  Future<void> refreshDashboard() async {
    setState(() {
      dashboardFuture = DiscoveryDashboardService.fetchDashboard(
        context.read<AuthService>().api,
      );
    });

    try {
      await dashboardFuture;
    } catch (_) {}
  }

  Widget summaryCard(
    String title,
    int value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 16),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget statisticsCard(
    String title,
    List<Map<String, dynamic>> data,
    String key,
  ) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (data.isEmpty)
              const Text('Belum ada data'),
            ...data.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item[key]?.toString() ?? '-',
                      ),
                    ),
                    Text(
                      item['jumlah'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DashboardData>(
      future: dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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
                const Text('Gagal memuat data Dashboard'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: refreshDashboard,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data!;

        return RefreshIndicator(
          onRefresh: refreshDashboard,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Ringkasan pengelolaan food waste',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: summaryCard(
                      'Total Laporan',
                      data.totalLaporan,
                      Icons.assignment_outlined,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: summaryCard(
                      'Total Porsi',
                      data.totalPorsi,
                      Icons.restaurant_outlined,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              statisticsCard(
                'Status Verifikasi',
                data.statusVerifikasi,
                'verification_status',
              ),
              const SizedBox(height: 8),
              statisticsCard(
                'Status Penanganan',
                data.statusPenanganan,
                'handling_status',
              ),
              const SizedBox(height: 8),
              statisticsCard(
                'Tindak Lanjut',
                data.tindakLanjut,
                'follow_up',
              ),
            ],
          ),
        );
      },
    );
  }
}