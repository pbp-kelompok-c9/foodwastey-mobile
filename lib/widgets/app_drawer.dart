import 'package:foodwastey_mobile/widgets/main_shell.dart';

import '../modules/event_management/screens/event_management_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../modules/auth/screens/login_screen.dart';
import '../modules/auth/screens/profile_screen.dart';
import '../modules/auth/screens/register_screen.dart';
import '../modules/auth/screens/user_list_screen.dart';
import '../modules/auth/services/auth_service.dart';
import '../modules/discovery_dashboard/screens/discovery_dashboard_screen.dart';
import '../modules/food_waste_management/screens/food_waste_management_screen.dart';
import '../modules/food_waste_reporting/screens/report_list_screen.dart';

/// Navigasi utama aplikasi. Setiap modul menambahkan ListTile ke bagiannya.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context)
      ..pop() // tutup drawer
      ..push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _logout(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    await context.read<AuthService>().logout();
    messenger.showSnackBar(const SnackBar(content: Text('Berhasil logout.')));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final account = auth.account;
    return Drawer(
      backgroundColor: AppColors.paper,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.accentDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'FoodWastey',
                  style: TextStyle(
                    color: AppColors.accentLight,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  account == null
                      ? 'Kurangi makanan terbuang di setiap acara.'
                      : '@${account.username} · ${account.roleLabel}',
                  style: const TextStyle(color: AppColors.accentLightActive),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Beranda'),
            onTap: () {
              Navigator.of(context).pop(); // tutup drawer
              MainShell.goTo(context, 0);
            },
          ),

          // ---- Modul lain (Event, Reporting, Management, Discovery) tambahkan di sini.
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Acara'),
            onTap: () => _push(context, const EventManagementScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.report),
            title: const Text('Laporan'),
            onTap: () => _push(context, const ReportListScreen()),
          ),

          if (account?.isAdmin == true)
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Kelola'),
              onTap: () => _push(context, const FoodWasteManagementScreen()),
            ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () => _push(context, const DiscoveryDashboardScreen()),
          ),

          const Divider(),
          // ---- Modul User & Authentication
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Direktori Pengguna'),
            onTap: () => _push(context, const UserListScreen()),
          ),
          if (auth.isLoggedIn) ...[
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('Profil Saya'),
              onTap: () => _push(context, const ProfileScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => _logout(context),
            ),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Masuk'),
              onTap: () => _push(context, const LoginScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Daftar'),
              onTap: () => _push(context, const RegisterScreen()),
            ),
          ],
        ],
      ),
    );
  }
}
