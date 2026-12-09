import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/theme.dart';
import '../../auth/services/auth_service.dart';
import '../widgets/event_login_prompt.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class EventManagementScreen extends StatefulWidget {
  const EventManagementScreen({super.key});
  @override
  State<EventManagementScreen> createState() => _EventManagementScreenState();
}

class _EventManagementScreenState extends State<EventManagementScreen> {
  final _search = TextEditingController();
  EventPage? _data;
  String? _error;
  String _query = '';
  int _page = 1, _request = 0;
  bool _loading = true;
  int? _shownFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accountId = context.watch<AuthService>().account?.id;
    if (accountId == _shownFor) return;
    _shownFor = accountId;
    ++_request;
    _data = null;
    _error = null;
    _loading = true;
    if (accountId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(page: 1);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({int? page, String? query}) async {
    if (context.read<AuthService>().account == null) return;
    final request = ++_request;
    final nextPage = page ?? _page;
    final nextQuery = query ?? _query;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await EventService(context.read<AuthService>().api)
          .list(query: nextQuery, page: nextPage);
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _page = nextPage;
        _query = nextQuery;
      });
    } on ApiException catch (e) {
      if (mounted && request == _request) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && request == _request) {
        setState(() => _error = 'Daftar acara belum dapat dimuat. Coba lagi.');
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) await _load(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthService>().account;
    final canCreate = account != null && (account.isEo || account.isSuperuser);
    return Scaffold(
      appBar: AppBar(title: const Text('Acara')),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => _open(const EventFormScreen()),
              icon: const Icon(Icons.add),
              label: const Text('Buat acara'),
            )
          : null,
      body: account == null
          ? const EventLoginPrompt()
          : RefreshIndicator(
              onRefresh: () => _load(page: 1),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Text(
                    'Temukan acara berbagi',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.inkDarker,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bersama, kurangi makanan terbuang di setiap acara.',
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) => _load(page: 1, query: value.trim()),
                    decoration: InputDecoration(
                      labelText: 'Cari nama atau lokasi acara',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Cari acara',
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () =>
                            _load(page: 1, query: _search.text.trim()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_error != null) ...[
                    Text(_error!),
                    TextButton(
                      onPressed: () => _load(),
                      child: const Text('Coba lagi'),
                    ),
                  ] else if (_data != null) ...[
                    Text(
                      '${_data!.count} acara ditemukan',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 12),
                    if (_data!.events.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(Icons.event_busy_outlined, size: 48),
                            SizedBox(height: 12),
                            Text('Belum ada acara yang sesuai.'),
                            Text('Coba kata kunci atau lokasi lain.'),
                          ],
                        ),
                      )
                    else
                      ..._data!.events.map(
                        (event) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () =>
                                  _open(EventDetailScreen(eventId: event.id)),
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.inkDarker,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(eventDateLabel(event.date)),
                                    const SizedBox(height: 6),
                                    Text(
                                      event.location,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Oleh ${event.ownerName}',
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_forward,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _page > 1
                              ? () => _load(page: _page - 1)
                              : null,
                          child: const Text('Sebelumnya'),
                        ),
                        Text('Halaman $_page'),
                        TextButton(
                          onPressed: _data!.hasNext
                              ? () => _load(page: _page + 1)
                              : null,
                          child: const Text('Berikutnya'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
