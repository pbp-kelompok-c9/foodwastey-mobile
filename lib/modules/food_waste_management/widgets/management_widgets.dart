import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/theme.dart';
import '../../auth/services/auth_service.dart';

const panelColor = Color(0xfffef9f3);
const mutedInk = Color(0xff59534c);

class StaffOnly extends StatelessWidget {
  const StaffOnly({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (auth.account?.isAdmin == true) {
      return KeyedSubtree(key: ValueKey(auth.account!.id), child: child);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen')),
      body: const Center(
        child: Text('Halaman ini hanya untuk staf pengelola laporan.'),
      ),
    );
  }
}

String managementError(Object error) {
  if (error is ApiException) {
    if (error.statusCode == 403) return 'Akses pengelolaan khusus staf.';
    return error.field('reason') ?? error.message;
  }
  return 'Data laporan gagal dibaca. Silakan muat ulang.';
}

String localDate(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.day}/${value.month}/${value.year} · ${two(value.hour)}:${two(value.minute)}';
}

class ManagementPanel extends StatelessWidget {
  const ManagementPanel({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: panelColor,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, this.status, {super.key});
  final String label, status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      'ditolak' || 'REJECTED' => (const Color(0xff973838), Colors.white),
      'diterima' ||
      'SUCCESS' ||
      'selesai' => (AppColors.accentDark, Colors.white),
      _ => (const Color(0xffe4d4c2), AppColors.ink),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class LoadError extends StatelessWidget {
  const LoadError(this.error, this.retry, {super.key});
  final Object error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(managementError(error), textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: const Text('Coba lagi')),
        ],
      ),
    ),
  );
}
