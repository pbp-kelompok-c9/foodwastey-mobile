import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/theme.dart';
import '../../auth/services/auth_service.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import 'event_form_screen.dart';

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
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final event = await EventService(context.read<AuthService>().api)
          .detail(widget.eventId);
      if (mounted) setState(() => _event = event);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Detail acara belum dapat dimuat.');
    } finally {
      if (mounted) setState(() => _loading = false);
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
      appBar: AppBar(title: const Text('Detail acara')),
      body: _loading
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
                  const Icon(
                    Icons.event_available_outlined,
                    size: 64,
                    color: AppColors.accentDark,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _event!.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('Tanggal & waktu'),
                    subtitle: Text(eventDateLabel(_event!.date)),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Lokasi'),
                    subtitle: SelectableText(_event!.location),
                  ),
                  if (_event!.latitude != null && _event!.longitude != null)
                    SelectableText(
                      'Koordinat: ${_event!.latitude}, ${_event!.longitude}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Penyelenggara'),
                    subtitle: Text(_event!.ownerName),
                  ),
                  const Divider(height: 32),
                  Text(
                    'Tentang acara',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _event!.description.isEmpty
                        ? 'Belum ada deskripsi acara.'
                        : _event!.description,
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
}
