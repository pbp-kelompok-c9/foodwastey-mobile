import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../modules/auth/screens/login_screen.dart';
import '../modules/auth/services/auth_service.dart';
import '../modules/discovery_dashboard/screens/discovery_screen.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('FoodWastey'),
      ),
      drawer: const AppDrawer(),
      body: auth.restoring
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                if (auth.restoreError != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.cloud_off),
                      title: const Text(
                        'Sesi belum bisa dipulihkan',
                      ),
                      subtitle: Text(auth.restoreError!),
                      trailing: TextButton(
                        onPressed: auth.restore,
                        child: const Text('Coba lagi'),
                      ),
                    ),
                  ),
                if (!auth.isLoggedIn)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: FilledButton.tonal(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
                      child: const Text('Masuk / Daftar'),
                    ),
                  ),
                const Expanded(
                  child: DiscoveryScreen(),
                ),
              ],
            ),
    );
  }
}