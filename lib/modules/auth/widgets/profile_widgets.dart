import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../models/profile.dart';

const _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatJoined(DateTime? date) =>
    date == null ? '-' : '${date.day} ${_months[date.month - 1]} ${date.year}';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar(this.profile, {super.key, this.radius = 24});

  final Profile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accentDark,
      foregroundColor: AppColors.accentLight,
      child: Text(profile.initial, style: TextStyle(fontSize: radius * 0.8)),
    );
  }
}

/// Kartu identitas: avatar, nama, username, kota, bio, dan tanggal bergabung.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard(this.profile, {super.key, this.subtitle});

  final Profile profile;

  /// Teks tambahan di bawah username, mis. peran akun.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProfileAvatar(profile, radius: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '@${profile.username}${subtitle == null ? '' : ' · $subtitle'}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(
              Icons.location_city_outlined,
              'Kota',
              profile.city.isEmpty ? 'Belum diisi' : profile.city,
            ),
            _InfoRow(
              Icons.calendar_today_outlined,
              'Bergabung',
              formatJoined(profile.joined),
            ),
            const SizedBox(height: 8),
            Text('Tentang', style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(profile.bio.isEmpty ? 'Belum ada bio.' : profile.bio),
          ],
        ),
      ),
    );
  }
}

/// Kontak (HP dan LINE). Bila server tidak mengirim kontak (belum login),
/// tampilkan ajakan masuk lewat [onLogin].
class ContactCard extends StatelessWidget {
  const ContactCard(this.profile, {super.key, this.onLogin});

  final Profile profile;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kontak', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (profile.hasContactInfo) ...[
              _InfoRow(
                Icons.phone_outlined,
                'Nomor HP',
                (profile.phone ?? '').isEmpty ? 'Belum diisi' : profile.phone!,
              ),
              _InfoRow(
                Icons.chat_bubble_outline,
                'ID LINE',
                (profile.lineId ?? '').isEmpty
                    ? 'Belum diisi'
                    : profile.lineId!,
              ),
            ] else ...[
              const Text(
                'Kontak hanya terlihat oleh pengguna yang sudah login.',
              ),
              if (onLogin != null) ...[
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: onLogin,
                  child: const Text('Masuk untuk melihat kontak'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.accentDark),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

/// Tampilan gagal memuat data dengan tombol coba lagi.
class LoadError extends StatelessWidget {
  const LoadError(this.message, {super.key, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.ink),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
