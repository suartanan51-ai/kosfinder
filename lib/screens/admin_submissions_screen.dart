import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

class AdminSubmissionsScreen extends StatefulWidget {
  const AdminSubmissionsScreen({super.key});

  @override
  State<AdminSubmissionsScreen> createState() => _AdminSubmissionsScreenState();
}

class _AdminSubmissionsScreenState extends State<AdminSubmissionsScreen> {
  final KosRepository _repository = KosRepository();
  late Future<List<Kos>> _submissionsFuture;
  final Set<String> _reviewingIds = {};

  @override
  void initState() {
    super.initState();
    _loadSubmissions();
  }

  void _loadSubmissions() {
    _submissionsFuture = _repository.getPendingSubmissions();
  }

  Future<void> _refresh() async {
    setState(_loadSubmissions);
    await _submissionsFuture;
  }

  String _formatPrice(double price) {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }

  Future<void> _approve(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui pengajuan?'),
        content: Text(
          'Kos "${kos.name}" akan ditampilkan sebagai kos tersedia.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _processReview(
      kos,
      () => _repository.approveSubmission(kos.id),
      'Pengajuan berhasil disetujui.',
    );
  }

  Future<void> _reject(Kos kos) async {
    final controller = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tolak pengajuan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Alasan penolakan',
            hintText: 'Masukkan alasan penolakan...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Tolak Pengajuan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (reason == null || !mounted) return;

    await _processReview(
      kos,
      () => _repository.rejectSubmission(kosId: kos.id, reason: reason),
      'Pengajuan berhasil ditolak.',
    );
  }

  Future<void> _processReview(
    Kos kos,
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_reviewingIds.contains(kos.id)) return;

    setState(() => _reviewingIds.add(kos.id));

    try {
      await action();
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));

      setState(_loadSubmissions);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses pengajuan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _reviewingIds.remove(kos.id));
      }
    }
  }

  Widget _buildSubmissionCard(Kos kos) {
    final photoUrl = _repository.photoUrl(kos.photoPath);
    final isReviewing = _reviewingIds.contains(kos.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            photoUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              height: 120,
              child: Center(child: Icon(Icons.broken_image, size: 40)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kos.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  _formatPrice(kos.price),
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Fasilitas: ${kos.facilities}'),
                const SizedBox(height: 8),
                Text('Alamat: ${kos.address ?? '-'}'),
                const SizedBox(height: 8),
                Text(
                  'Pemilik: ${kos.ownerId}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                const Chip(
                  avatar: Icon(Icons.hourglass_top, size: 18),
                  label: Text('Menunggu persetujuan'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: isReviewing ? null : () => _approve(kos),
                        icon: const Icon(Icons.check),
                        label: const Text('Setujui'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isReviewing ? null : () => _reject(kos),
                        icon: const Icon(Icons.close),
                        label: const Text('Tolak'),
                      ),
                    ),
                  ],
                ),
                if (isReviewing)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrean Pengajuan Kos'),
        actions: [
          IconButton(
            onPressed: () => setState(_loadSubmissions),
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<Kos>>(
        future: _submissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat antrean:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(_loadSubmissions),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final submissions = snapshot.data ?? [];

          if (submissions.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 140),
                  Icon(Icons.inbox_outlined, size: 72, color: Colors.grey),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Belum ada pengajuan kos yang menunggu.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${submissions.length} pengajuan menunggu persetujuan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                ...submissions.map(_buildSubmissionCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
