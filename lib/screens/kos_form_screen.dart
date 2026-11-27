import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../services/location_service.dart';
import '../services/photo_service.dart';

class KosFormScreen extends StatefulWidget {
  const KosFormScreen({super.key, this.kos});

  final Kos? kos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _facilitiesController = TextEditingController();
  final _addressController = TextEditingController();

  final PhotoService _photoService = PhotoService();
  final LocationService _locationService = LocationService();
  final KosRepository _repository = KosRepository();

  Uint8List? _photoBytes;
  String _photoExtension = 'jpg';
  String _photoContentType = 'image/jpeg';

  double? _latitude;
  double? _longitude;

  bool _isPicking = false;
  bool _isGettingLocation = false;
  bool _isSaving = false;

  bool get _isEditing => widget.kos != null;

  String? get _existingPhotoUrl {
    final kos = widget.kos;
    if (kos == null) return null;

    return Supabase.instance.client.storage
        .from('kos-photos')
        .getPublicUrl(kos.photoPath);
  }

  @override
  void initState() {
    super.initState();

    final kos = widget.kos;
    if (kos != null) {
      _nameController.text = kos.name;
      _priceController.text = kos.price.toStringAsFixed(0);
      _facilitiesController.text = kos.facilities;
      _addressController.text = kos.address ?? '';
      _latitude = kos.latitude;
      _longitude = kos.longitude;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _facilitiesController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  Future<void> _pickPhoto() async {
    setState(() => _isPicking = true);

    try {
      final XFile? file = await _photoService.pickImage();
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final extension = file.name.split('.').last.toLowerCase();

      if (!mounted) return;

      setState(() {
        _photoBytes = bytes;
        _photoExtension = ['jpg', 'jpeg', 'png', 'webp'].contains(extension)
            ? (extension == 'jpeg' ? 'jpg' : extension)
            : 'jpg';

        _photoContentType =
            file.mimeType ??
            switch (_photoExtension) {
              'png' => 'image/png',
              'webp' => 'image/webp',
              _ => 'image/jpeg',
            };
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memilih foto: $error')));
    } finally {
      if (mounted) setState(() => _isPicking = false);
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
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_photoBytes == null && !_isEditing) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto kamar wajib dipilih.')),
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi GPS wajib diambil.')),
      );
      return;
    }

    final priceText = _priceController.text.trim().replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final price = double.tryParse(priceText);

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan harga yang valid.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditing && widget.kos!.status == 'rejected') {
        await _repository.resubmitRejectedKos(
          kos: widget.kos!,
          name: _nameController.text,
          price: price,
          facilities: _facilitiesController.text,
          address: _addressController.text,
          latitude: _latitude!,
          longitude: _longitude!,
          photoBytes: _photoBytes,
          photoExtension: _photoExtension,
          photoContentType: _photoContentType,
        );
      } else if (_isEditing) {
        await _repository.updateKos(
          kos: widget.kos!,
          name: _nameController.text,
          price: price,
          facilities: _facilitiesController.text,
          address: _addressController.text,
          latitude: _latitude!,
          longitude: _longitude!,
          photoBytes: _photoBytes,
          photoExtension: _photoExtension,
          photoContentType: _photoContentType,
        );
      } else {
        await _repository.createKos(
          name: _nameController.text,
          price: price,
          facilities: _facilitiesController.text,
          address: _addressController.text,
          photoBytes: _photoBytes!,
          photoExtension: _photoExtension,
          photoContentType: _photoContentType,
          latitude: _latitude!,
          longitude: _longitude!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? (widget.kos!.status == 'rejected'
                      ? 'Pengajuan berhasil dikirim ulang. Status: menunggu persetujuan.'
                      : 'Informasi kos berhasil diperbarui.')
                : 'Data kos berhasil dikirim untuk persetujuan admin.',
          ),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menyimpan kos: $error')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.kos?.status == 'rejected'
              ? 'Perbaiki Pengajuan Ditolak'
              : (_isEditing ? 'Edit Informasi Kos' : 'Tambah Kos'),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Foto Kamar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 210,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photoBytes != null
                      ? Image.memory(
                          _photoBytes!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : _isEditing
                      ? Image.network(
                          _existingPhotoUrl!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Text('Foto lama tidak dapat dimuat'),
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 48),
                            SizedBox(height: 8),
                            Text('Belum ada foto yang dipilih'),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isPicking || _isSaving ? null : _pickPhoto,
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
                const Divider(height: 32),
                Text(
                  'Informasi Kos',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kos',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => _requiredValidator(value, 'Nama kos'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Kos per Bulan',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final required = _requiredValidator(value, 'Harga');
                    if (required != null) return required;

                    final price = double.tryParse(
                      value!.trim().replaceAll(RegExp(r'[^0-9]'), ''),
                    );

                    if (price == null || price <= 0) {
                      return 'Masukkan harga yang valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _facilitiesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Fasilitas',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => _requiredValidator(value, 'Fasilitas'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Lokasi Kos',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => _requiredValidator(value, 'Alamat'),
                ),
                const Divider(height: 32),
                Text(
                  'Lokasi Kos',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isGettingLocation || _isSaving
                      ? null
                      : _getLocation,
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
                        : 'Perbarui Lokasi GPS',
                  ),
                ),
                if (_latitude != null && _longitude != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Koordinat GPS',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text('Latitude: $_latitude'),
                          Text('Longitude: $_longitude'),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _submitForm,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : _isEditing
                        ? (widget.kos!.status == 'rejected'
                              ? 'Kirim Ulang Pengajuan'
                              : 'Simpan Perubahan')
                        : 'Simpan dan Kirim Pengajuan',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
