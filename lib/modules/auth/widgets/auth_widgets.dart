import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';

/// Kotak pesan error umum (mis. "Username atau password salah").
class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message!,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner "Sesi belum bisa dipulihkan" + tombol coba lagi, ditampilkan di Beranda
/// bila token tersimpan gagal dipulihkan karena koneksi/server bermasalah.
class SessionRestoreBanner extends StatelessWidget {
  const SessionRestoreBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (auth.restoreError == null) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: const Icon(Icons.cloud_off),
        title: const Text('Sesi belum bisa dipulihkan'),
        subtitle: Text(auth.restoreError!),
        trailing: TextButton(
          onPressed: auth.restore,
          child: const Text('Coba lagi'),
        ),
      ),
    );
  }
}
