import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/theme.dart';
import '../../auth/services/auth_service.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import 'event_form_screen.dart';
import '../widgets/event_login_prompt.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final int eventId;
  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  Event? _event;
  String? _error;
  bool _loading = true, _deleting = false;
  int? _shownFor;
  int _request = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accountId = context.watch<AuthService>().account?.id;
    if (accountId == _shownFor) return;
    _shownFor = accountId;
    ++_request;
    _event = null;
    _error = null;
    _loading = true;
    if (accountId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  Future<void> _load() async {
    if (context.read<AuthService>().account == null) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final event = await EventService(context.read<AuthService>().api)
          .detail(widget.eventId);
      if (mounted && request == _request) setState(() => _event = event);
    } on ApiException catch (e) {
      if (mounted && request == _request) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && request == _request) {
        setState(() => _error = 'Detail acara belum dapat dimuat.');
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus acara?'),
        content: Text(
          'Acara “${_event!.name}” akan dihapus. Acara yang sudah memiliki laporan tidak dapat dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus acara'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await EventService(context.read<AuthService>().api)
          .delete(widget.eventId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Acara berhasil dihapus.')));
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthService>().account;
    final canEdit =
        account != null &&
        _event != null &&
        (account.isSuperuser ||
            (account.isEo && account.id == _event!.ownerId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Acara')),
      body: account == null
          ? const EventLoginPrompt()
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  Card(
                    color: AppColors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.event_available_outlined,
                            size: 64,
                            color: AppColors.accentDark,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _event!.name,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: AppColors.inkDarker,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 24),
                          _information(
                            'Tanggal & waktu',
                            eventDateLabel(_event!.date),
                            Icons.schedule,
                          ),
                          const SizedBox(height: 16),
                          _information(
                            'Lokasi',
                            _event!.location,
                            Icons.place_outlined,
                          ),
                          if (_event!.latitude != null &&
                              _event!.longitude != null)
                            SelectableText(
                              'Koordinat: ${_event!.latitude}, ${_event!.longitude}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          const SizedBox(height: 16),
                          _information(
                            'Penyelenggara',
                            _event!.ownerName,
                            Icons.person_outline,
                          ),
                          const Divider(height: 32),
                          Text(
                            'Tentang acara',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.inkDarker,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _event!.description.isEmpty
                                ? 'Belum ada deskripsi acara.'
                                : _event!.description,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (canEdit) ...[
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: _deleting
                          ? null
                          : () async {
                              final changed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EventFormScreen(event: _event),
                                ),
                              );
                              if (changed == true && mounted) await _load();
                            },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit acara'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _deleting ? null : _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(_deleting ? 'Menghapus…' : 'Hapus acara'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _information(String label, String value, IconData icon) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.accentDark),
        filled: true,
        fillColor: AppColors.white,
      ),
      child: SelectableText(
        value,
        style: const TextStyle(color: AppColors.inkDarker),
      ),
    );
  }
}
