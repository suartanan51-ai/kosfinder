import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import 'kos_form_screen.dart';

class MyKosScreen extends StatefulWidget {
  const MyKosScreen({super.key});

  @override
  State<MyKosScreen> createState() => _MyKosScreenState();
}

class _MyKosScreenState extends State<MyKosScreen> {
  final KosRepository _repository = KosRepository();
  late Future<List<Kos>> _kosFuture;

  @override
  void initState() {
    super.initState();
    _loadKos();
  }

  void _loadKos() {
    _kosFuture = _repository.getMyKos();
  }

  Future<void> _refreshKos() async {
    setState(_loadKos);
    await _kosFuture;
  }

  Future<void> _editKos(Kos kos) async {
    final result = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => KosFormScreen(kos: kos)));

    if (result == true && mounted) {
      setState(_loadKos);
    }
  }

  Future<void> _deleteKos(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kos?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${kos.name}"? '
          'Data kos yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _repository.deleteKos(kos);

      if (!mounted) return;

      setState(_loadKos);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kos berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus kos: $error')));
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'pending':
        return 'Menunggu persetujuan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Widget _buildKosCard(Kos kos) {
    final statusColor = _statusColor(kos.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kos.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${kos.price.toStringAsFixed(0)} / bulan',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('Fasilitas: ${kos.facilities}'),
            if (kos.address != null && kos.address!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Alamat: ${kos.address}'),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _statusLabel(kos.status),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (kos.rejectionReason != null &&
                kos.rejectionReason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Alasan penolakan: ${kos.rejectionReason}',
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _editKos(kos),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    kos.status == 'rejected'
                        ? 'Perbaiki & Kirim Ulang'
                        : 'Edit Kos',
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: () => _deleteKos(kos),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kos Saya'),
        actions: [
          IconButton(
            onPressed: _refreshKos,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<Kos>>(
        future: _kosFuture,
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
                      'Gagal memuat daftar kos.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(_loadKos),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final kosList = snapshot.data ?? [];

          if (kosList.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshKos,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(Icons.home_work_outlined, size: 64),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Anda belum memiliki data kos.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshKos,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: kosList.length,
              itemBuilder: (context, index) {
                return _buildKosCard(kosList[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
