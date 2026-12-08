import 'package:flutter/material.dart';

import 'discovery_screen.dart';
import 'dashboard_screen.dart';

class DiscoveryDashboardScreen extends StatelessWidget {
  const DiscoveryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Discovery & Dashboard'),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.search),
                text: 'Discovery',
              ),
              Tab(
                icon: Icon(Icons.dashboard_outlined),
                text: 'Dashboard',
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DiscoveryScreen(),
            DashboardScreen(),
          ],
        ),
      ),
    );
  }
}