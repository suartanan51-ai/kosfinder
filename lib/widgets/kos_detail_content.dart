import 'package:flutter/material.dart';

import '../models/kos.dart';

class KosDetailContent extends StatelessWidget {
  const KosDetailContent({super.key, required this.kos});

  final Kos kos;

  String get formattedPrice {
    final price = kos.price.toStringAsFixed(0);
    final formatted = price.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp $formatted / bulan';
  }

  String get availabilityText {
    return kos.availableRooms > 0
        ? '${kos.availableRooms} kamar tersedia'
        : 'Kamar sedang tidak tersedia';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPhoto(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kos.name,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  formattedPrice,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.meeting_room_outlined),
                    const SizedBox(width: 8),
                    Text(
                      availabilityText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
                const Divider(height: 32),
                _buildSectionTitle('Fasilitas'),
                const SizedBox(height: 8),
                Text(
                  kos.facilities,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('Lokasi'),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        kos.address?.isNotEmpty == true
                            ? kos.address!
                            : 'Alamat belum tersedia',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
                if (kos.latitude != null && kos.longitude != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Koordinat: ${kos.latitude}, ${kos.longitude}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto() {
    if (kos.photoPath.startsWith('http')) {
      return Image.network(
        kos.photoPath,
        width: double.infinity,
        height: 250,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _photoPlaceholder(),
      );
    }

    return _photoPlaceholder();
  }

  Widget _photoPlaceholder() {
    return Container(
      width: double.infinity,
      height: 250,
      color: Colors.grey.shade200,
      child: const Icon(Icons.home_outlined, size: 75, color: Colors.grey),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
