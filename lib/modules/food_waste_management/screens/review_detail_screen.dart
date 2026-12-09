import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/services/auth_service.dart';
import '../models/report_review.dart';
import '../services/management_service.dart';
import '../widgets/management_widgets.dart';

class ReviewDetailScreen extends StatelessWidget {
  const ReviewDetailScreen(this.reportId, {super.key, this.claimId});
  final String reportId;
  final int? claimId;

  @override
  Widget build(BuildContext context) =>
      StaffOnly(child: _ReviewDetail(reportId, claimId));
}

class _ReviewDetail extends StatefulWidget {
  const _ReviewDetail(this.id, this.claimId);
  final String id;
  final int? claimId;
  @override
  State<_ReviewDetail> createState() => _ReviewDetailState();
}

class _ReviewDetailState extends State<_ReviewDetail> {
  late final service = ManagementService(context.read<AuthService>().api);
  late Future<ReportReview> data;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    data = service.detail(widget.id);
  }

  void reload() {
    final future = service.detail(widget.id);
    // The request may finish before FutureBuilder attaches on the next frame.
    future.ignore();
    setState(() {
      data = future;
    });
  }

  Future<void> submit(
    Future<ReportReview> Function() action,
    String message,
  ) async {
    if (busy || !mounted) return;
    setState(() => busy = true);
    try {
      final updated = await action();
      if (!mounted) return;
      setState(() {
        data = Future.value(updated);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(managementError(error))));
      reload();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> confirm(String title, String subject) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(subject),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> reject(ReportReview item) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason != null && mounted) {
      await submit(() => service.reject(item.id, reason), 'Laporan ditolak.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.claimId == null ? 'Detail Laporan' : 'Detail Klaim'),
    ),
    body: FutureBuilder<ReportReview>(
      future: data,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return LoadError(snapshot.error!, reload);
        final item = snapshot.requireData;
        final food = item.report;
        final claims = item.claims.where(
          (c) => widget.claimId == null || widget.claimId == c.id,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ManagementPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.foodName,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  StatusBadge(item.verificationLabel, item.verification),
                  if (food.picture != null)
                    _photo(food.picture!, 'Foto makanan'),
                  _field('Pelapor', food.reportedByUsername),
                  _field('Porsi', '${food.foodPortion} porsi'),
                  _field('Lokasi', food.location),
                  _field('Event', food.eventLabel),
                  _field('Batas konsumsi', localDate(food.bestBefore)),
                  _field('Opsi penjemputan', food.pickupOption),
                  _field('Dilaporkan', localDate(food.createdAt)),
                  if (food.details.isNotEmpty)
                    _field('Keterangan', food.details),
                  if (item.reviewer != null)
                    _field('Diverifikasi oleh', item.reviewer!),
                  if (item.reviewedAt != null)
                    _field('Waktu verifikasi', localDate(item.reviewedAt!)),
                  if (item.reason.isNotEmpty)
                    _field('Alasan penolakan', item.reason),
                ],
              ),
            ),
            if (widget.claimId == null) ...[
              const SizedBox(height: 12),
              if (item.pending)
                ManagementPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () async {
                                if (await confirm(
                                      'Terima laporan?',
                                      food.foodName,
                                    ) &&
                                    mounted) {
                                  await submit(
                                    () => service.accept(item.id),
                                    'Laporan diterima.',
                                  );
                                }
                              },
                        child: const Text('Terima laporan'),
                      ),
                      TextButton(
                        onPressed: busy ? null : () => reject(item),
                        child: const Text('Tolak laporan'),
                      ),
                    ],
                  ),
                ),
              if (item.accepted)
                ManagementPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _field('Status penanganan', item.handlingLabel),
                      _field('Tindak lanjut', item.followUpLabel),
                      if (item.canSetFollowUp)
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final value in const {
                              'dijual': 'Dijual',
                              'dibagikan': 'Dibagikan',
                              'diolah': 'Diolah',
                            }.entries)
                              ChoiceChip(
                                label: Text(value.value),
                                selected: item.followUp == value.key,
                                onSelected: busy
                                    ? null
                                    : (selected) {
                                        if (selected) {
                                          submit(
                                            () => service.followUp(
                                              item.id,
                                              value.key,
                                            ),
                                            'Tindak lanjut disimpan.',
                                          );
                                        }
                                      },
                              ),
                          ],
                        ),
                      if (item.nextHandling != null) ...[
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: item.canAdvance && !busy
                              ? () async {
                                  if (await confirm(
                                        'Perbarui penanganan?',
                                        '${food.foodName} → ${item.nextHandlingLabel}',
                                      ) &&
                                      mounted) {
                                    await submit(
                                      () => service.advance(
                                        item.id,
                                        item.nextHandling!,
                                      ),
                                      'Status penanganan diperbarui.',
                                    );
                                  }
                                }
                              : null,
                          child: Text('Tandai ${item.nextHandlingLabel}'),
                        ),
                        if (!item.canAdvance)
                          const Text(
                            'Pilih tindak lanjut sebelum menyelesaikan laporan.',
                          ),
                      ],
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 16),
            Text(
              'Bukti pengambilan',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (claims.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Belum ada klaim pengambilan.'),
              ),
            for (final claim in claims)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ManagementPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pengambilan #${claim.id} · ${claim.user}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(claim.label, claim.status),
                      ),
                      _field('Diklaim pada', localDate(claim.created)),
                      _field('Batas unggah bukti', localDate(claim.expires)),
                      if (claim.uploaded != null)
                        _field('Diunggah', localDate(claim.uploaded!)),
                      if (claim.completed != null)
                        _field('Disetujui', localDate(claim.completed!)),
                      if (claim.proof != null)
                        _photo(claim.proof!, 'Foto bukti pengambilan')
                      else
                        const Text('Foto bukti belum tersedia.'),
                      if (claim.status == 'REVIEW') ...[
                        FilledButton(
                          onPressed: busy || claim.proof == null
                              ? null
                              : () => decide(claim, true),
                          child: const Text('Setujui pengambilan'),
                        ),
                        TextButton(
                          onPressed: busy ? null : () => decide(claim, false),
                          child: const Text('Tolak pengambilan'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (busy) const LinearProgressIndicator(),
          ],
        );
      },
    ),
  );

  Future<void> decide(PickupClaim claim, bool approve) async {
    final action = approve ? 'Setujui' : 'Tolak';
    if (await confirm(
          '$action bukti pengambilan?',
          'Pengambilan #${claim.id} oleh ${claim.user}',
        ) &&
        mounted) {
      await submit(
        () => service.decideClaim(claim.id, approve: approve),
        approve ? 'Pengambilan disetujui.' : 'Bukti pengambilan ditolak.',
      );
    }
  }

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(value),
      ],
    ),
  );

  Widget _photo(String url, String label) {
    final source = Uri.parse(service.api.baseUrl).resolve(url).toString();
    Widget picture(BoxFit fit) => Image.network(
      source,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      fit: fit,
      semanticLabel: label,
      errorBuilder: (_, _, _) => Center(child: Text('$label gagal dimuat.')),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: InteractiveViewer(child: picture(BoxFit.contain)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: picture(BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();
  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  String reason = '';
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tolak laporan?'),
    content: TextField(
      autofocus: true,
      maxLength: 500,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Alasan penolakan'),
      onChanged: (text) => setState(() => reason = text.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      TextButton(
        onPressed: reason.isEmpty ? null : () => Navigator.pop(context, reason),
        child: const Text('Tolak'),
      ),
    ],
  );
}
