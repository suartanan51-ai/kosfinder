import 'package:flutter/material.dart';

class KosFilter extends StatefulWidget {
  const KosFilter({super.key, required this.onApply, required this.onReset});

  final void Function(double? minPrice, double? maxPrice) onApply;
  final VoidCallback onReset;

  @override
  State<KosFilter> createState() => _KosFilterState();
}

class _KosFilterState extends State<KosFilter> {
  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final minPrice = double.tryParse(_minController.text.trim());
    final maxPrice = double.tryParse(_maxController.text.trim());

    if (_minController.text.trim().isNotEmpty && minPrice == null) {
      _showError('Harga minimum tidak valid.');
      return;
    }

    if (_maxController.text.trim().isNotEmpty && maxPrice == null) {
      _showError('Harga maksimum tidak valid.');
      return;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      _showError('Harga minimum tidak boleh melebihi harga maksimum.');
      return;
    }

    widget.onApply(minPrice, maxPrice);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _resetFilter() {
    _minController.clear();
    _maxController.clear();
    widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga minimum',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga maksimum',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _applyFilter,
                  icon: const Icon(Icons.filter_list),
                  label: const Text('Terapkan'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _resetFilter,
                child: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
