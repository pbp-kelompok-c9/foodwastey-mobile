import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/theme.dart';
import '../../event_management/models/event.dart';
import '../../event_management/services/event_service.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../widgets/report_image.dart';

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key, this.report});
  final Report? report; // null = laporan baru

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  late final TextEditingController _foodName;
  late final TextEditingController _portion;
  late final TextEditingController _location;
  late final TextEditingController _details;
  late final TextEditingController _eventText;
  late final Future<List<Event>> _eventsFuture;
  String? _relatedEventId;
  DateTime? _bestBefore;
  String _pickupOption = 'ambil sendiri';

  bool get _isEdit => widget.report != null;

  @override
  void initState() {
    super.initState();
    final r = widget.report;
    // Kalau r null, semuanya kosong/default. Kalau ada, terisi dari report (untuk mode edit).
    _foodName = TextEditingController(text: r?.foodName ?? '');
    _portion = TextEditingController(text: r?.foodPortion.toString() ?? '');
    _location = TextEditingController(text: r?.location ?? '');
    _details = TextEditingController(text: r?.details ?? '');
    _bestBefore = r?.bestBefore;
    _pickupOption = r?.pickupOption ?? 'ambil sendiri';
    _eventText = TextEditingController(text: r?.event ?? '');
    _relatedEventId = r?.relatedEventId;
    _eventsFuture = _loadEvents();
  }

  @override
  void dispose() {
    _foodName.dispose();
    _portion.dispose();
    _location.dispose();
    _details.dispose();
    super.dispose();
  }

  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _pickBestBefore() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _bestBefore ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_bestBefore ?? now),
    );
    if (time == null) return;
    setState(() {
      _bestBefore = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Map<String, dynamic> _changedFields() {
    final r = widget.report!;
    final changes = <String, dynamic>{};

    if (_foodName.text.trim() != r.foodName) {
      changes['food_name'] = _foodName.text.trim();
    }
    final portion = int.tryParse(_portion.text.trim());
    if (portion != null && portion != r.foodPortion) {
      changes['food_portion'] = portion;
    }
    if (_relatedEventId != r.relatedEventId) {
      changes['related_event'] = _relatedEventId; // null = lepas event
    }
    if (_relatedEventId == null && _eventText.text.trim() != r.event) {
      changes['event'] = _eventText.text.trim();
    }
    if (_location.text.trim() != r.location) {
      changes['location'] = _location.text.trim();
    }
    if (_details.text.trim() != r.details) {
      changes['details'] = _details.text.trim();
    }
    if (_pickupOption != r.pickupOption) {
      changes['pickup_option'] = _pickupOption;
    }
    if (_bestBefore != null && _bestBefore != r.bestBefore) {
      changes['best_before'] = _bestBefore!.toUtc().toIso8601String();
    }

    return changes;
  }

  Future<List<Event>> _loadEvents() async {
    final service = context.read<EventService>();
    final all = <Event>[];
    var page = 1;

    while (true) {
      final result = await service.list(page: page);
      all.addAll(result.events);
      if (!result.hasNext || page >= 20) break; // batas aman 20 halaman
      page++;
    }
    return all;
  }

  Future<void> _submit() async {
    if (_isEdit) {
      // mode edit
      final changes = _changedFields();
      if (changes.isEmpty && _pickedImage == null) {
        Navigator.pop(
          context,
          false,
        ); // tidak ada yang berubah, tidak ada penanda berhasil diperbarui
        return;
      }
      await context.read<ReportService>().updateReport(
        widget.report!.id!,
        changes,
        _pickedImage,
      );
    } else {
      final eventId = _relatedEventId == null
          ? null
          : int.tryParse(_relatedEventId!);
      await context.read<ReportService>().createReport({
        'food_name': _foodName.text.trim(),
        'food_portion': int.parse(_portion.text.trim()),
        'best_before': _bestBefore!.toUtc().toIso8601String(),
        'location': _location.text.trim(),
        'related_event': eventId,
        'pickup_option': _pickupOption,
        'details': _details.text.trim(),
        if (eventId == null) 'event': _eventText.text.trim(),
      }, _pickedImage);
    }
    if (mounted) {
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(
            _isEdit
                ? 'Laporan berhasil diperbarui!'
                : 'Laporan berhasil ditambahkan!',
            style: TextStyle(fontWeight: FontWeight(900)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lanjut'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_bestBefore == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih waktu kedaluwarsa')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _submit();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  final _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _pickedBytes; // untuk preview (jalan di web dan Android)

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1280, // kecilkan ukuran sebelum upload
      imageQuality: 80,
    );
    if (file == null) return; // user membatalkan
    final bytes = await file.readAsBytes();
    setState(() {
      _pickedImage = file;
      _pickedBytes = bytes;
    });
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih foto dari galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil foto dengan kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Laporan' : 'Laporan Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: _showSourceSheet,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _pickedBytes != null
                          ? Image.memory(
                              _pickedBytes!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.accentDark,
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: ReportImage(
                                picture: widget.report?.picture,
                                width: double.infinity,
                                height: 150,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ketuk untuk memilih foto',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _foodName,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Makanan',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Jenis makanan wajib diisi maksimal 255 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _portion,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Porsi'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 1) {
                        return 'Jumlah porsi makanan wajib diisi.';
                      }
                      if (n > 1000) {
                        return 'Maksimal 1000. Silakan buat laporan terpisah.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _pickBestBefore,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Waktu Kedaluwarsa',
                      ),
                      child: Text(
                        _bestBefore == null
                            ? 'Pilih waktu kedaluwarsa...'
                            : _fmt(_bestBefore!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(labelText: 'Lokasi'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Lokasi spesifik makanan wajib diisi maksimal 255 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<Event>>(
                    future: _eventsFuture,
                    builder: (context, snap) {
                      final events = snap.data ?? [];
                      final value =
                          events.any((e) => e.id.toString() == _relatedEventId)
                          ? _relatedEventId
                          : null;

                      return DropdownButtonFormField<String?>(
                        initialValue: value,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Event'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Pilih event yang sesuai...'),
                          ),
                          ...events.map(
                            (e) => DropdownMenuItem<String?>(
                              value: e.id.toString(),
                              child: Text(
                                e.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _relatedEventId = v),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _pickupOption,
                    decoration: const InputDecoration(
                      labelText: 'Opsi Penjemputan',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ambil sendiri',
                        child: Text('Ambil Sendiri'),
                      ),
                      DropdownMenuItem(
                        value: 'diantar',
                        child: Text('Diantar'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _pickupOption = v!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _details,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Tambahan',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Deskripsi tambahan wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _saving ? null : _onSubmit,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEdit ? 'Simpan Perubahan' : 'Buat Laporan'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Batal'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
