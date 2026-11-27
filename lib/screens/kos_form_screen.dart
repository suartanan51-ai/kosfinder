import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/photo_service.dart';
import '../widgets/kos_form.dart';

class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key});

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final PhotoService _photoService = PhotoService();

  Uint8List? _photoBytes;
  bool _isPicking = false;

  Future<void> _pickPhoto() async {
    setState(() => _isPicking = true);

    try {
      final XFile? file = await _photoService.pickImage();

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() => _photoBytes = bytes);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memilih foto: $error')));
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _removePhoto() {
    setState(() => _photoBytes = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Kos')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Foto Kamar', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Container(
                height: 210,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: _photoBytes == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 48),
                          SizedBox(height: 8),
                          Text('Belum ada foto yang dipilih'),
                        ],
                      )
                    : Image.memory(
                        _photoBytes!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isPicking ? null : _pickPhoto,
                icon: _isPicking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_library_outlined),
                label: Text(
                  _isPicking ? 'Memilih foto...' : 'Pilih Foto dari Galeri',
                ),
              ),
              if (_photoBytes != null)
                TextButton.icon(
                  onPressed: _removePhoto,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus Foto'),
                ),
              const Divider(height: 32),
              const KosForm(),
            ],
          ),
        ),
      ),
    );
  }
}
