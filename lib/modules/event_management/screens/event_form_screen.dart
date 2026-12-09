import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../auth/services/auth_service.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../widgets/event_login_prompt.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.event});
  final Event? event;
  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _location = TextEditingController(),
      _description = TextEditingController();
  DateTime? _date;
  double? _latitude, _longitude;
  bool _saving = false, _searching = false;
  String? _error, _locationError;
  Map<String, List<String>> _fieldErrors = {};
  List<Map<String, dynamic>> _locations = [];
  int _searchRequest = 0;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    if (event != null) {
      _name.text = event.name;
      _location.text = event.location;
      _description.text = event.description;
      _date = event.date;
      _latitude = event.latitude;
      _longitude = event.longitude;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _canManage {
    final account = context.read<AuthService>().account;
    return account != null &&
        (account.isSuperuser ||
            (account.isEo &&
                (widget.event == null || widget.event!.ownerId == account.id)));
  }

  String? _field(String key) => _fieldErrors[key]?.join('\n');

  Future<void> _pickDate() async {
    final now = eventWib(DateTime.now());
    final initial = _date == null ? now : eventWib(_date!);
    final day = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      helpText: 'Tanggal acara (WIB)',
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      helpText: 'Waktu acara (WIB)',
    );
    if (time == null || !mounted) return;
    setState(() {
      _date = DateTime.utc(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ).subtract(const Duration(hours: 7));
      _fieldErrors.remove('event_date');
    });
    _form.currentState?.validate();
  }

  Future<void> _findLocations() async {
    final query = _location.text.trim();
    if (query.length < 3 || query.length > 200) {
      setState(
        () => _locationError =
            'Isi nama tempat atau alamat sepanjang 3–200 karakter.',
      );
      return;
    }
    final request = ++_searchRequest;
    setState(() {
      _searching = true;
      _locations = [];
      _locationError = null;
    });
    try {
      final results = await EventService(context.read<AuthService>().api)
          .locations(query);
      if (mounted && request == _searchRequest) {
        setState(() {
          _locations = results;
          if (results.isEmpty) _locationError = 'Lokasi tidak ditemukan. Kamu tetap bisa mengisi alamat manual.';
        });
      }
    } on ApiException catch (e) {
      if (mounted && request == _searchRequest) {
        setState(
          () => _locationError = '${e.message} Alamat dapat diisi manual.',
        );
      }
    } catch (_) {
      if (mounted && request == _searchRequest) {
        setState(
          () => _locationError =
              'Pencarian belum tersedia. Isi alamat secara manual.',
        );
      }
    } finally {
      if (mounted && request == _searchRequest) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _save() async {
    if (!_canManage) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _fieldErrors = {};
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final values = <String, dynamic>{
        'name': _name.text.trim(),
        'event_date': _date!.toUtc().toIso8601String(),
        'location': _location.text.trim(),
        'description': _description.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
      };
      await EventService(context.read<AuthService>().api)
          .save(values, id: widget.event?.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.event == null
                ? 'Acara berhasil dibuat.'
                : 'Perubahan acara disimpan.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _fieldErrors = Map.of(e.fieldErrors);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Acara belum dapat disimpan. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AuthService>().account;
    final title = widget.event == null ? 'Buat Acara' : 'Edit Acara';
    if (!_canManage) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: account == null
            ? const EventLoginPrompt()
            : const Center(
                child: Text(
                  'Kamu tidak memiliki izin untuk mengelola acara ini.',
                ),
              ),
      );
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: AbsorbPointer(
          absorbing: _saving,
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Lengkapi informasi acara',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nama, waktu, dan lokasi wajib diisi. Semua waktu menggunakan WIB.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  maxLength: 200,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nama acara',
                    errorText: _field('name'),
                  ),
                  onChanged: (_) => setState(() => _fieldErrors.remove('name')),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Nama acara wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  validator: (_) {
                    if (_date == null) return 'Pilih tanggal dan waktu acara.';
                    final original = widget.event?.date;
                    final unchanged =
                        original != null &&
                        _date!.millisecondsSinceEpoch ~/ 60000 ==
                            original.millisecondsSinceEpoch ~/ 60000;
                    if (!unchanged &&
                        _date!.millisecondsSinceEpoch ~/ 60000 <
                            DateTime.now().millisecondsSinceEpoch ~/ 60000) {
                      return 'Tanggal dan waktu acara tidak boleh sudah lewat.';
                    }
                    return null;
                  },
                  builder: (field) => InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Tanggal & waktu (WIB)',
                        errorText: _field('event_date') ?? field.errorText,
                        suffixIcon: const Icon(Icons.calendar_month_outlined),
                      ),
                      child: Text(
                        _date == null
                            ? 'Pilih tanggal dan waktu'
                            : eventDateLabel(_date!),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _location,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Alamat lokasi',
                    errorText: _field('location'),
                    helperText: 'Cari lokasi atau isi alamat secara manual.',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Lokasi acara wajib diisi.'
                      : null,
                  onChanged: (_) => setState(() {
                    _latitude = null;
                    _longitude = null;
                    _locations = [];
                    _locationError = null;
                    _fieldErrors.remove('location');
                    ++_searchRequest;
                    _searching = false;
                  }),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _searching ? null : _findLocations,
                  icon: const Icon(Icons.search),
                  label: Text(_searching ? 'Mencari lokasi…' : 'Cari lokasi'),
                ),
                if (_locationError != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(_locationError!),
                  ),
                ..._locations.map(
                  (item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.place_outlined),
                    title: Text('${item['name']}'),
                    onTap: () => setState(() {
                      _location.text = '${item['name']}';
                      _latitude = double.tryParse('${item['latitude']}');
                      _longitude = double.tryParse('${item['longitude']}');
                      _locations = [];
                      _locationError = null;
                      _fieldErrors.remove('location');
                    }),
                  ),
                ),
                if (_latitude != null)
                  const Text(
                    'Lokasi terpilih. Koordinat akan disimpan bersama acara.',
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: SelectableText(
                    '© OpenStreetMap contributors · https://www.openstreetmap.org/copyright',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi acara (opsional)',
                    alignLabelWithHint: true,
                    errorText: _field('description'),
                  ),
                  onChanged: (_) =>
                      setState(() => _fieldErrors.remove('description')),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Menyimpan…' : 'Simpan acara'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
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
