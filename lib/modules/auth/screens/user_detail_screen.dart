import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/profile_widgets.dart';
import 'login_screen.dart';

/// Profil publik pengguna lain. Kontak hanya dikirim server bila sudah login.
class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({super.key, required this.username});

  final String username;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  Profile? _profile;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final profile = await ProfileService(context.read<AuthService>().api)
          .fetchUser(widget.username);
      if (mounted) setState(() => _profile = profile);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _login() async {
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (ok == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final isOwner = auth.account?.username == widget.username;
    return Scaffold(
      appBar: AppBar(title: Text('@${widget.username}')),
      body: _profile == null
          ? (_error != null
                ? LoadError(_error!, onRetry: _load)
                : const Center(child: CircularProgressIndicator()))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ProfileHeaderCard(
                    _profile!,
                    subtitle: isOwner ? 'Kamu' : null,
                  ),
                  const SizedBox(height: 8),
                  ContactCard(
                    _profile!,
                    onLogin: auth.isLoggedIn ? null : _login,
                  ),
                ],
              ),
            ),
    );
  }
}
