import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../widgets/kos_detail_content.dart';

class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({super.key, required this.kos});

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Kos')),
      body: KosDetailContent(kos: kos),
    );
  }
}
