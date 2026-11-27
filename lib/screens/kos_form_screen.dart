import 'package:flutter/material.dart';

import '../widgets/kos_form.dart';

class KosFormScreen extends StatelessWidget {
  const KosFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Kos')),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: KosForm(),
        ),
      ),
    );
  }
}
