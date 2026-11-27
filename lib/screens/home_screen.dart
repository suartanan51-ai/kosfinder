import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../services/auth_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/kos_card.dart';
import '../widgets/kos_filter.dart';
import 'kos_detail_screen.dart';
import 'my_kos_screen.dart';
import 'admin_submissions_screen.dart';
import 'kos_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository});

  final KosRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  KosRepository? _repository;
  final _authService = AuthService();
  late Future<Map<String, dynamic>?> _profileFuture;
  late Future<List<Kos>> _kosFuture;

  String _searchQuery = '';
  double? _minPrice;
  double? _maxPrice;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository;
    _profileFuture = _authService.getCurrentProfile();
    _loadKos();
  }

  KosRepository get repository => _repository ??= KosRepository();

  void _loadKos() {
    try {
      _kosFuture = repository.searchAndFilterApprovedKos(
        name: _searchQuery,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
      );
    } catch (error) {
      _kosFuture = Future.error(error);
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout gagal: $error')));
    }
  }

  void _openMyKos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MyKosScreen()),
    );
  }

  void _openAdminSubmissions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminSubmissionsScreen()),
    );
  }

  void _openKosForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const KosFormScreen()),
    );
  }

  void _searchKos(String query) {
    setState(() {
      _searchQuery = query;
      _loadKos();
    });
  }

  void _applyPriceFilter(double? minPrice, double? maxPrice) {
    setState(() {
      _minPrice = minPrice;
      _maxPrice = maxPrice;
      _loadKos();
    });
  }

  void _resetPriceFilter() {
    setState(() {
      _minPrice = null;
      _maxPrice = null;
      _loadKos();
    });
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
        actions: [
          FutureBuilder<Map<String, dynamic>?>(
            future: _profileFuture,
            builder: (context, snapshot) {
              if (snapshot.data?['role'] != 'admin') {
                return const SizedBox.shrink();
              }

              return IconButton(
                tooltip: 'Antrean Pengajuan',
                onPressed: _openAdminSubmissions,
                icon: const Icon(Icons.assignment_outlined),
              );
            },
          ),
          IconButton(
            tooltip: 'Tambah Kos',
            onPressed: _openKosForm,
            icon: const Icon(Icons.add_home_work_outlined),
          ),
          IconButton(
            tooltip: 'Kos Saya',
            onPressed: _openMyKos,
            icon: const Icon(Icons.home_work_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: _searchKos,
              decoration: InputDecoration(
                hintText: 'Cari nama kos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () => _searchKos(''),
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          KosFilter(onApply: _applyPriceFilter, onReset: _resetPriceFilter),
          Expanded(
            child: FutureBuilder<List<Kos>>(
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
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: kosList.length,
                    itemBuilder: (context, index) {
                      final kos = kosList[index];
                      return KosCard(
                        kos: kos,
                        onTap: () => _openKosDetail(kos),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_minPrice != null || _maxPrice != null) {
      return const EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'Kos tidak ditemukan',
        message: 'Tidak ada kos yang sesuai dengan rentang harga tersebut. Coba ubah filter harga.',
      );
    }

    if (_searchQuery.trim().isNotEmpty) {
      return const EmptyState(
        icon: Icons.search_off_outlined,
        title: 'Kos tidak ditemukan',
        message: 'Tidak ada kos dengan nama tersebut. Periksa kata kunci pencarian kamu.',
      );
    }

    return const EmptyState(
      icon: Icons.home_work_outlined,
      title: 'Belum ada kos tersedia',
      message: 'Kos yang sudah disetujui akan muncul di sini.',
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
