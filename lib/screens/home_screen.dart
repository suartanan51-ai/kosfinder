import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../widgets/kos_card.dart';
import 'kos_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository});

  final KosRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Kos>> _kosFuture;

  @override
  void initState() {
    super.initState();
    _loadKos();
  }

  void _loadKos() {
    try {
      final repository = widget.repository ?? KosRepository();
      _kosFuture = repository.getApprovedKos();
    } catch (error) {
      _kosFuture = Future.error(error);
    }
  }

  Future<void> _refreshKos() async {
    setState(_loadKos);
    await _kosFuture;
  }

  void _openKosDetail(Kos kos) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => KosDetailScreen(kos: kos)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KosFinder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Kos>>(
        future: _kosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final kosList = snapshot.data ?? [];

          if (kosList.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshKos,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: kosList.length,
              itemBuilder: (context, index) {
                final kos = kosList[index];

                return KosCard(kos: kos, onTap: () => _openKosDetail(kos));
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_work_outlined, size: 65, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Belum ada kos tersedia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Kos yang sudah disetujui akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Gagal memuat daftar kos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Periksa koneksi internet lalu coba lagi.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                setState(_loadKos);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
