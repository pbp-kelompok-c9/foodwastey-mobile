import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/profile_widgets.dart';
import 'user_detail_screen.dart';

/// Direktori pengguna: cari nama/username, saring kota, dan muat 12 pengguna per halaman.
class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final _search = TextEditingController();
  final _users = <Profile>[];
  List<String> _cities = const [];
  String _city = '';
  int _page = 0;
  int _count = 0;
  bool _hasNext = true;
  bool _loading = false;
  String? _error;

  /// Menandai permintaan terbaru agar hasil pencarian lama yang datang belakangan diabaikan.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() {
    _users.clear();
    _page = 0;
    _hasNext = true;
    return _loadMore();
  }

  Future<void> _loadMore() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ProfileService(context.read<AuthService>().api)
          .listUsers(query: _search.text, city: _city, page: _page + 1);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _users.addAll(result.results);
        _page = result.page;
        _count = result.count;
        _hasNext = result.hasNext;
        _cities = result.cities;
      });
    } on ApiException catch (e) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthService>().isLoggedIn;
    return Scaffold(
      appBar: AppBar(title: const Text('Direktori Pengguna')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _reload(),
                  decoration: InputDecoration(
                    labelText: 'Cari nama atau username',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Cari',
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: _reload,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _city,
                  decoration: const InputDecoration(
                    labelText: 'Kota',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Semua kota'),
                    ),
                    for (final city in {
                      ..._cities,
                      if (_city.isNotEmpty) _city,
                    })
                      DropdownMenuItem(value: city, child: Text(city)),
                  ],
                  onChanged: (value) {
                    _city = value ?? '';
                    _reload();
                  },
                ),
                if (!isLoggedIn)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Masuk untuk melihat kontak pengguna.',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_users.isEmpty) {
      if (_error != null) return LoadError(_error!, onRetry: _reload);
      if (_loading) return const Center(child: CircularProgressIndicator());
      return const Center(child: Text('Tidak ada pengguna yang cocok.'));
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _users.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('$_count pengguna ditemukan'),
            );
          }
          if (index == _users.length + 1) return _buildFooter();
          final user = _users[index - 1];
          return Card(
            child: ListTile(
              leading: ProfileAvatar(user, radius: 20),
              title: Text(user.name),
              subtitle: Text(
                [
                  '@${user.username}',
                  if (user.city.isNotEmpty) user.city,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => UserDetailScreen(username: user.username),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return TextButton(onPressed: _loadMore, child: Text('$_error Coba lagi'));
    }
    if (!_hasNext) return const SizedBox.shrink();
    return OutlinedButton(
      onPressed: _loadMore,
      child: const Text('Muat lebih banyak'),
    );
  }
}
