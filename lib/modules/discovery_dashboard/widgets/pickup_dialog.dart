import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../../auth/services/auth_service.dart';
import '../services/discovery_dashboard_service.dart';

class PickupDialog extends StatefulWidget {
  final String foodName;
  final int claimId;
  final DateTime expiredAt;
  final DateTime serverNow;

  const PickupDialog({
    super.key,
    required this.foodName,
    required this.claimId,
    required this.expiredAt,
    required this.serverNow,
  });

  @override
  State<PickupDialog> createState() => _PickupDialogState();
}

class _PickupDialogState extends State<PickupDialog> {
  Timer? timer;
  final Stopwatch stopwatch = Stopwatch();

  int remainingSeconds = 0;

  Uint8List? photoBytes;
  String? photoName;
  String? errorMessage;

  bool isUploading = false;
  bool isPicking = false;

  @override
  void initState() {
    super.initState();

    stopwatch.start();
    updateTimer();

    if (remainingSeconds > 0) {
      timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => updateTimer(),
      );
    }
  }

  void updateTimer() {
    final remaining = widget.expiredAt
        .difference(widget.serverNow)
        .inMilliseconds - stopwatch.elapsedMilliseconds;

    if (!mounted) return;

    setState(() {
      remainingSeconds =
          remaining > 0 ? (remaining / 1000).ceil() : 0;
    });

    if (remainingSeconds == 0) {
      timer?.cancel();
    }
  }

  String formatTime() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> pickPhoto() async {
    if (remainingSeconds == 0 || isPicking || isUploading) {
      return;
    }

    setState(() {
      isPicking = true;
      errorMessage = null;
    });

    try {
      final file = await FilePicker.pickFile(
        type: FileType.image,
      );

      if (file == null || !mounted) return;

      final size = await file.length();

      if (size != null && size > 5 * 1024 * 1024) {
        throw Exception('Ukuran foto maksimal 5 MB.');
      }

      final bytes = await file.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        throw Exception('Ukuran foto maksimal 5 MB.');
      }

      if (!mounted) return;

      if (remainingSeconds == 0) return;

      if (bytes.isEmpty) {
        throw Exception('File foto kosong.');
      }

      setState(() {
        photoBytes = bytes;
        photoName = file.name;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isPicking = false;
        });
      }
    }
  }

  Future<void> uploadPhoto() async {
    if (remainingSeconds == 0 ||
        photoBytes == null ||
        photoName == null ||
        isUploading ||
        isPicking) {
      return;
    }

    final auth = context.read<AuthService>();

    setState(() {
      isUploading = true;
      errorMessage = null;
    });

    try {
      final result =
          await DiscoveryDashboardService.uploadProof(
        auth.api,
        widget.claimId,
        photoBytes!,
        photoName!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                'Foto berhasil diunggah.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expired = remainingSeconds == 0;
    final busy = isPicking || isUploading;

    return PopScope(
      canPop: expired && !busy,
      child: AlertDialog(
        title: const Text('Pengambilan Makanan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.foodName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Icon(
                Icons.timer_outlined,
                size: 48,
                color: expired ? Colors.red : Colors.green,
              ),
              const SizedBox(height: 12),
              Text(
                formatTime(),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: remainingSeconds <= 60
                      ? Colors.red
                      : Colors.green,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                expired
                    ? 'Waktu pengambilan sudah habis.'
                    : 'Upload foto bukti sebelum waktu habis.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (photoBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 280,
                    height: 180,
                    child: Image.memory(
                      photoBytes!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) {
                        return const Center(
                          child: Text('Preview foto tidak tersedia.'),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  photoName ?? '',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: expired || busy
                      ? null
                      : pickPhoto,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    photoBytes == null
                        ? 'Pilih Foto'
                        : 'Ganti Foto',
                  ),
                ),
              ),
              const Text(
                'Ukuran maksimal 5 MB',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: expired ||
                          photoBytes == null ||
                          busy
                      ? null
                      : uploadPhoto,
                  icon: isUploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.upload_file),
                  label: Text(
                    isUploading
                        ? 'Mengunggah...'
                        : 'Upload Foto Bukti',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: expired && !busy
                ? () => Navigator.of(context).pop()
                : null,
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}