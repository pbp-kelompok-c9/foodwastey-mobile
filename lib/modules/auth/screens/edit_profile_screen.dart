import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../models/profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../widgets/auth_widgets.dart';

/// Form ubah profil. Mengembalikan [Profile] terbaru lewat Navigator.pop bila berhasil.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final Profile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _displayName = TextEditingController(
    text: widget.profile.displayName,
  );
  late final _city = TextEditingController(text: widget.profile.city);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _phone = TextEditingController(text: widget.profile.phone ?? '');
  late final _lineId = TextEditingController(text: widget.profile.lineId ?? '');
  bool _loading = false;
  ApiException? _error;

  static final _phonePattern = RegExp(r'^\+?[0-9]{8,15}$');

  @override
  void dispose() {
    for (final c in [_displayName, _city, _bio, _phone, _lineId]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await ProfileService(context.read<AuthService>().api)
          .update({
            'display_name': _displayName.text.trim(),
            'city': _city.text.trim(),
            'bio': _bio.text.trim(),
            'phone': _phone.text.trim(),
            'line_id': _lineId.text.trim(),
          });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
      Navigator.of(context).pop(profile);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _maxLength(String? value, int max) =>
      (value ?? '').trim().length > max ? 'Maksimal $max karakter.' : null;

  @override
  Widget build(BuildContext context) {
    final generalError =
        _error != null &&
            _error!.fieldErrors.keys.every((k) => k == 'non_field_errors')
        ? _error!.message
        : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorBanner(generalError),
                TextFormField(
                  controller: _displayName,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nama tampilan',
                    hintText: 'Nama yang ditampilkan ke pengguna lain',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    errorText: _error?.field('display_name'),
                  ),
                  validator: (v) => _maxLength(v, 80),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _city,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Kota',
                    hintText: 'Depok',
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    errorText: _error?.field('city'),
                  ),
                  validator: (v) => _maxLength(v, 60),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _bio,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: InputDecoration(
                    labelText: 'Tentang saya',
                    hintText: 'Ceritakan sedikit tentang dirimu',
                    alignLabelWithHint: true,
                    errorText: _error?.field('bio'),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nomor HP',
                    hintText: '081234567890',
                    helperText:
                        'Hanya terlihat oleh pengguna yang sudah login.',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    errorText: _error?.field('phone'),
                  ),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    return value.isEmpty || _phonePattern.hasMatch(value)
                        ? null
                        : 'Gunakan 8-15 digit angka, boleh diawali tanda +.';
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lineId,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'ID LINE',
                    hintText: 'foodwastey',
                    helperText:
                        'Hanya terlihat oleh pengguna yang sudah login.',
                    prefixIcon: const Icon(Icons.chat_bubble_outline),
                    errorText: _error?.field('line_id'),
                  ),
                  validator: (v) => _maxLength(v, 40),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
