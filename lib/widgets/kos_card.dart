import 'package:flutter/material.dart';

import '../models/kos.dart';

class KosCard extends StatelessWidget {
  const KosCard({super.key, required this.kos, this.onTap});

  final Kos kos;
  final VoidCallback? onTap;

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
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (kos.photoPath.startsWith('http'))
              Image.network(
                kos.photoPath,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _imagePlaceholder(),
              )
            else
              _imagePlaceholder(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kos.name,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formattedPrice,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.meeting_room_outlined, size: 18),
                      const SizedBox(width: 6),
                      Text(availabilityText),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kos.facilities,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (kos.address != null && kos.address!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 18),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            kos.address!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 170,
      width: double.infinity,
      color: Colors.grey.shade200,
      child: const Icon(Icons.home_outlined, size: 55, color: Colors.grey),
    );
  }
}
