import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';

/// Konfirmasi hapus akun dengan mengetik ulang username, sama seperti di situs web.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _confirm = TextEditingController();
  bool _loading = false;
  ApiException? _error;

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit(String username) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final message = await context.read<AuthService>().deleteAccount(
        _confirm.text.trim(),
      );
      messenger.showSnackBar(SnackBar(content: Text(message)));
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = context.watch<AuthService>().account?.username ?? '';
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hapus akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 56,
                  color: scheme.error,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Akun, profil, dan laporan milikmu akan dihapus permanen dan tidak bisa '
                  'dikembalikan. Akun yang masih memiliki acara harus menghapus acaranya '
                  'terlebih dahulu.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ErrorBanner(
                  _error?.fieldErrors.containsKey('confirm_username') == true
                      ? null
                      : _error?.message,
                ),
                TextFormField(
                  controller: _confirm,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Ketik username kamu untuk konfirmasi',
                    hintText: username,
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: _error?.field('confirm_username'),
                  ),
                  validator: (v) => (v ?? '').trim() != username
                      ? 'Username tidak cocok.'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: _loading ? null : () => _submit(username),
                  child: _loading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Hapus akun permanen'),
                ),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
