import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../services/location_service.dart';
import '../services/photo_service.dart';
import '../widgets/kos_form.dart';

class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key});

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final PhotoService _photoService = PhotoService();
  final LocationService _locationService = LocationService();

  Uint8List? _photoBytes;
  double? _latitude;
  double? _longitude;

  bool _isPicking = false;
  bool _isGettingLocation = false;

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

  Future<void> _getLocation() async {
    setState(() => _isGettingLocation = true);

    try {
      final Position position = await _locationService.getCurrentPosition();

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lokasi berhasil diambil.')));
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Pengaturan',
            onPressed: () {
              if (message.contains('permanen')) {
                _locationService.openAppSettings();
              } else if (message.contains('GPS tidak aktif')) {
                _locationService.openLocationSettings();
              }
            },
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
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
              Text('Lokasi Kos', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isGettingLocation ? null : _getLocation,
                icon: _isGettingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _isGettingLocation
                      ? 'Mengambil lokasi...'
                      : 'Ambil Lokasi GPS',
                ),
              ),
              if (_latitude != null && _longitude != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.green),
                            SizedBox(width: 8),
                            Text(
                              'Lokasi berhasil didapatkan',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Latitude: $_latitude'),
                        Text('Longitude: $_longitude'),
                      ],
                    ),
                  ),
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
