import 'package:flutter/material.dart';

class KosForm extends StatefulWidget {
  const KosForm({super.key});

  @override
  State<KosForm> createState() => _KosFormState();
}

class _KosFormState extends State<KosForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _facilitiesController = TextEditingController();
  final _addressController = TextEditingController();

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

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Validasi form berhasil. Data belum disimpan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Informasi Kos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Kos',
              hintText: 'Masukkan nama kos',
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
              hintText: 'Contoh: 750000',
              prefixText: 'Rp ',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final required = _requiredValidator(value, 'Harga');
              if (required != null) return required;

              final price = double.tryParse(
                value!.trim().replaceAll('.', '').replaceAll(',', ''),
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
              hintText: 'Contoh: Kasur, lemari, Wi-Fi, kamar mandi',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            validator: (value) => _requiredValidator(value, 'Fasilitas'),
          ),
          const SizedBox(height: 16),
          Text('Foto Kamar', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined, size: 30),
                SizedBox(height: 8),
                Text('Pemilihan foto tersedia pada tahap T17'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Alamat Lokasi Kos',
              hintText: 'Masukkan alamat kos',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            validator: (value) => _requiredValidator(value, 'Alamat'),
          ),
          const SizedBox(height: 8),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.location_on_outlined),
            title: Text('Koordinat GPS'),
            subtitle: Text('Pengambilan lokasi tersedia pada tahap T18'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submitForm,
            icon: const Icon(Icons.check),
            label: const Text('Validasi Data Kos'),
          ),
        ],
      ),
    );
  }
}
