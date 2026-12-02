import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';

/// Halaman Sisa Produksi / Waste (Revisi Poin 5 - Anak Owner)
/// Anak Owner mencatat bahan/kue gagal produksi atau kedaluwarsa, yang otomatis mengurangi stok.
class SisaProduksiScreen extends StatefulWidget {
  const SisaProduksiScreen({super.key});

  @override
  State<SisaProduksiScreen> createState() => _SisaProduksiScreenState();
}

class _SisaProduksiScreenState extends State<SisaProduksiScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  late String _selectedIngredientId;
  String _inputUnit = 'g';
  String _selectedReason = 'Kue / Adonan Gagal Produksi';
  final _qtyController = TextEditingController();
  final _customReasonController = TextEditingController();

  final List<String> _reasons = [
    'Kue / Adonan Gagal Produksi',
    'Kue Gosong di Oven',
    'Bahan Kedaluwarsa / Busuk',
    'Tumpah / Rusak di Dapur',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _selectedIngredientId = _store.ingredients.first['id'] as String;
    _syncUnit();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _qtyController.dispose();
    _customReasonController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _syncUnit() {
    final ing = _store.ingredients
        .firstWhere((i) => i['id'] == _selectedIngredientId);
    _inputUnit = ing['unit'] as String;
  }

  List<String> _unitOptionsFor(String baseUnit) {
    if (baseUnit == 'g') return ['g', 'kg'];
    if (baseUnit == 'ml') return ['ml', 'L'];
    return [baseUnit];
  }

  void _submitWaste() {
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0.0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah sisa produksi / waste yang valid.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final finalReason = _selectedReason == 'Lainnya' &&
            _customReasonController.text.trim().isNotEmpty
        ? _customReasonController.text.trim()
        : _selectedReason;

    // TODO: Integrasi API -> POST /api/waste (CodeIgniter 4)
    final msg = _store.recordWaste(
      ingredientId: _selectedIngredientId,
      qty: qty,
      inputUnit: _inputUnit,
      reason: finalReason,
    );

    _qtyController.clear();
    _customReasonController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIng = _store.ingredients
        .firstWhere((i) => i['id'] == _selectedIngredientId);
    final unitOptions = _unitOptionsFor(selectedIng['unit'] as String);
    if (!unitOptions.contains(_inputUnit)) {
      _inputUnit = unitOptions.first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sisa Produksi / Waste',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            Text(
              'Catat bahan terbuang / kue gagal produksi',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catat Bahan / Sisa Terbuang',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedIngredientId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Bahan Baku Terpakai / Rusak',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _store.ingredients.map((ing) {
                      final stockText = _store.formatQuantity(
                        (ing['stock'] as num).toDouble(),
                        ing['unit'] as String,
                      );
                      return DropdownMenuItem<String>(
                        value: ing['id'] as String,
                        child: Text(
                          '${ing['name']} (Stok: $stockText)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedIngredientId = val;
                          _syncUnit();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Jumlah Terbuang',
                            hintText: 'Contoh: 250',
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _inputUnit,
                          decoration: InputDecoration(
                            labelText: 'Satuan',
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: unitOptions
                              .map((u) =>
                                  DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _inputUnit = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedReason,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Penyebab / Keterangan',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _reasons
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedReason = val);
                    },
                  ),
                  if (_selectedReason == 'Lainnya') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customReasonController,
                      decoration: InputDecoration(
                        labelText: 'Detail Alasan',
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: _submitWaste,
                      icon: const Icon(Icons.delete_sweep_outlined,
                          color: Colors.white),
                      label: const Text(
                        'Catat Waste & Kurangi Stok',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Log Sisa Produksi / Waste',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _store.wasteHistory.length,
              itemBuilder: (context, index) {
                final wst = _store.wasteHistory[index];
                final qtyStr = _store.formatQuantity(
                  (wst['qty'] as num).toDouble(),
                  wst['unit'] as String,
                );
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wst['itemName'] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              'Alasan: ${wst['reason']}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textBrown),
                            ),
                            Text(
                              '${wst['recordedBy']} • ${wst['date']}',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.softRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '-$qtyStr',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
