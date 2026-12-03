import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';

/// Halaman Pembelian Bahan Baku (Revisi Poin 5 - Owner)
/// Owner mencatat pembelian bahan masuk yang langsung menambah stok gudang.
class PembelianBahanScreen extends StatefulWidget {
  const PembelianBahanScreen({super.key});

  @override
  State<PembelianBahanScreen> createState() => _PembelianBahanScreenState();
}

class _PembelianBahanScreenState extends State<PembelianBahanScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  late String _selectedIngredientId;
  String _inputUnit = 'g';
  final _qtyController = TextEditingController();
  final _costController = TextEditingController();
  final _supplierController = TextEditingController(text: 'TBK Cahaya Baking');
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedIngredientId = _store.ingredients.first['id'] as String;
    _syncDefaultUnit();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _qtyController.dispose();
    _costController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _syncDefaultUnit() {
    final ing = _store.ingredients
        .firstWhere((i) => i['id'] == _selectedIngredientId);
    final baseUnit = ing['unit'] as String;
    _inputUnit = baseUnit == 'g' ? 'kg' : (baseUnit == 'ml' ? 'L' : baseUnit);
  }

  List<String> _unitOptionsFor(String baseUnit) {
    if (baseUnit == 'g') return ['kg', 'g'];
    if (baseUnit == 'ml') return ['L', 'ml'];
    return [baseUnit];
  }

  Future<void> _submitPurchase() async {
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0.0;
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah pembelian bahan yang valid (> 0).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final res = await _store.recordPurchase(
      ingredientId: _selectedIngredientId,
      qty: qty,
      inputUnit: _inputUnit,
      totalCost: cost,
      supplier: _supplierController.text.trim(),
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;
    _qtyController.clear();
    _costController.clear();
    _notesController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Pembelian diproses'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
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
              'Pembelian Bahan Baku',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            Text(
              'Catat bahan masuk untuk menambah stok gudang',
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Form Pembelian Baru',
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
                      labelText: 'Pilih Bahan Baku',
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
                          _syncDefaultUnit();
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
                            labelText: 'Jumlah Beli',
                            hintText: 'Contoh: 5',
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
                  TextField(
                    controller: _costController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Total Biaya Pembelian (Rp)',
                      hintText: 'Contoh: 85000',
                      prefixIcon: const Icon(Icons.payments_outlined,
                          color: AppColors.secondary),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _supplierController,
                    decoration: InputDecoration(
                      labelText: 'Nama Supplier / Toko',
                      prefixIcon: const Icon(Icons.storefront_outlined,
                          color: AppColors.secondary),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Catatan (Opsional)',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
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
                      onPressed: _submitPurchase,
                      icon: const Icon(Icons.add_shopping_cart,
                          color: Colors.white),
                      label: const Text(
                        'Simpan Pembelian & Tambah Stok',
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
              'Riwayat Pembelian Bahan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final purList = _store.stockHistory
                    .where((h) => h['jenis_mutasi'] == 'Masuk')
                    .toList();
                if (purList.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Belum ada riwayat pembelian.',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: purList.length,
                  itemBuilder: (context, index) {
                    final pur = purList[index];
                    final qty = double.tryParse(
                            pur['jumlah_perubahan'].toString()) ??
                        0.0;
                    final qtyStr = _store.formatQuantity(
                        qty, (pur['satuan'] ?? 'kg').toString());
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
                                  (pur['nama_bahan'] ?? '-').toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${pur['dicatat_oleh_nama'] ?? '-'} • ${pur['waktu_mutasi'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey),
                                ),
                                if ((pur['keterangan'] ?? '')
                                    .toString()
                                    .isNotEmpty)
                                  Text(
                                    pur['keterangan'].toString(),
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textBrown),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.softGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '+$qtyStr',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
