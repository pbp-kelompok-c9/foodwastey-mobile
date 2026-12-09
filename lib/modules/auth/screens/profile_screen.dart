import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/profile_widgets.dart';
import 'delete_account_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

/// Halaman "Profil Saya": data profil lengkap termasuk kontak, ubah profil, dan hapus akun.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Profile? _profile;
  String? _error;
  bool _loading = false;

  /// Username yang profilnya sedang ditampilkan. Halaman ini bisa tetap hidup
  /// sebagai tab, jadi profil dimuat ulang setiap kali akun yang login berganti.
  String? _shownFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final username = context.watch<AuthService>().account?.username;
    if (username == _shownFor) return;
    _shownFor = username;
    _profile = null;
    _error = null;
    if (username != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await ProfileService(context.read<AuthService>().api)
          .fetchOwn();
      if (mounted) setState(() => _profile = profile);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push<Profile>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: _profile!)),
    );
    if (updated != null && mounted) setState(() => _profile = updated);
  }

  // Setelah login berhasil, profil dimuat otomatis lewat didChangeDependencies.
  void _login() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: !auth.isLoggedIn
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Masuk untuk melihat dan mengubah profilmu.'),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _login, child: const Text('Masuk')),
                  ],
                ),
              ),
            )
          : _profile == null
          ? (_error != null
                ? LoadError(_error!, onRetry: _load)
                : const Center(child: CircularProgressIndicator()))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_loading) const LinearProgressIndicator(),
                  ProfileHeaderCard(
                    _profile!,
                    subtitle: auth.account!.roleLabel,
                  ),
                  const SizedBox(height: 8),
                  ContactCard(_profile!),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.mail_outline),
                      title: const Text('Email'),
                      subtitle: Text(
                        auth.account!.email.isEmpty ? '-' : auth.account!.email,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Ubah profil'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DeleteAccountScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus akun'),
                  ),
                ],
              ),
            ),
    );
  }
}
