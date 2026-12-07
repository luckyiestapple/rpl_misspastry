import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/pastry_ui.dart';

/// Halaman Stock Opname (Revisi Poin 5 - Owner & Anak Owner)
/// Pengecekan stok fisik di gudang dan penyesuaian otomatis jika ada selisih dengan stok sistem.
class StockOpnameScreen extends StatefulWidget {
  final String actorLabel;

  const StockOpnameScreen({
    super.key,
    this.actorLabel = 'Ibu Melati (Owner)',
  });

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  final Map<String, TextEditingController> _physicalControllers = {};
  final Map<String, TextEditingController> _noteControllers = {};
  String _selectedIngredientId = 'ALL';

  @override
  void initState() {
    super.initState();
    _initControllers();
    _store.addListener(_onStoreChanged);
  }

  void _initControllers() {
    for (final ing in _store.ingredients) {
      final id = ing['id'] as String;
      final stock = (ing['stock'] as num).toDouble();
      _physicalControllers[id] = TextEditingController(
        text: stock == stock.roundToDouble()
            ? stock.toInt().toString()
            : stock.toStringAsFixed(1),
      );
      _noteControllers[id] = TextEditingController();
    }
  }

  void _syncControllersFromStore() {
    for (final ing in _store.ingredients) {
      final id = ing['id'] as String;
      final stock = (ing['stock'] as num).toDouble();
      _physicalControllers[id]?.text = stock == stock.roundToDouble()
          ? stock.toInt().toString()
          : stock.toStringAsFixed(1);
      _noteControllers[id]?.clear();
    }
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    for (final c in _physicalControllers.values) {
      c.dispose();
    }
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _submitOpname() async {
    final List<Map<String, dynamic>> itemsPayload = [];

    for (final ing in _store.ingredients) {
      final id = ing['id'] as String;
      final systemStock = (ing['stock'] as num).toDouble();
      final val = double.tryParse(_physicalControllers[id]?.text.trim() ?? '');
      if (val == null || val < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nilai stok fisik ${ing['name']} tidak valid.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final note = _noteControllers[id]?.text.trim() ?? '';
      if ((val - systemStock).abs() > 0.0001 && note.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Keterangan wajib diisi untuk ${ing['name']} karena ada selisih stok.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final idNum = int.tryParse(id);
      if (idNum != null) {
        itemsPayload.add({
          'id_bahan': idNum,
          'stok_nyata': val,
          'keterangan': note,
        });
      }
    }

    final res = await _store.performStockOpname(items: itemsPayload);
    if (!mounted) return;
    _syncControllersFromStore();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Stock opname diproses'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PastryAppBar(
        title: 'Stock Opname Gudang',
        subtitle: 'Cocokkan stok sistem dengan stok fisik gudang',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softAmber,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.fact_check_outlined, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Masukkan jumlah fisik hasil penghitungan gudang sesuai satuan tertera. Sistem akan menghitung selisih otomatis.',
                      style: TextStyle(fontSize: 11, color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_store.ingredients.isNotEmpty) ...[
              DropdownButtonFormField<String>(
                initialValue: _selectedIngredientId == 'ALL' ||
                        _store.ingredients
                            .any((i) => i['id'] == _selectedIngredientId)
                    ? _selectedIngredientId
                    : 'ALL',
                decoration: const InputDecoration(
                  labelText: 'Pilih Bahan Baku untuk Stock Opname',
                  prefixIcon:
                      Icon(Icons.filter_list, color: AppColors.primary),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'ALL',
                    child: Text(
                        'Semua Bahan Baku (${_store.ingredients.length} item)'),
                  ),
                  ..._store.ingredients.map((ing) => DropdownMenuItem(
                        value: ing['id'] as String,
                        child: Text(
                            '${ing['name']} (Sistem: ${_store.formatQuantity((ing['stock'] as num).toDouble(), ing['unit'] as String)})'),
                      )),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedIngredientId = val);
                  }
                },
              ),
              const SizedBox(height: 12),
            ],
            Builder(builder: (context) {
              final displayedIngredients = _selectedIngredientId == 'ALL'
                  ? _store.ingredients
                  : _store.ingredients
                      .where((i) => i['id'] == _selectedIngredientId)
                      .toList();
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayedIngredients.length,
                itemBuilder: (context, index) {
                  final ing = displayedIngredients[index];
                final id = ing['id'] as String;
                final unit = ing['unit'] as String;
                final systemStock = (ing['stock'] as num).toDouble();
                final physicalInput = double.tryParse(
                        _physicalControllers[id]?.text.trim() ?? '') ??
                    systemStock;
                final diff = physicalInput - systemStock;

                Color diffColor = Colors.grey;
                String diffLabel = 'Sesuai (0 $unit)';
                if (diff > 0.001) {
                  diffColor = Colors.green;
                  diffLabel = '+${_store.formatQuantity(diff, unit)} (Lebih)';
                } else if (diff < -0.001) {
                  diffColor = Colors.red;
                  diffLabel =
                      '-${_store.formatQuantity(diff.abs(), unit)} (Kurang)';
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              ing['name'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: diffColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              diffLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: diffColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stok Sistem: ${_store.formatQuantity(systemStock, unit)} (${systemStock.toStringAsFixed(0)} $unit)',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _physicalControllers[id],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'Stok Fisik ($unit)',
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.background,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _noteControllers[id],
                              decoration: InputDecoration(
                                labelText: 'Catatan Selisih',
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.background,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              );
            }),
            const SizedBox(height: 8),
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
                onPressed: _submitOpname,
                icon: const Icon(Icons.save_outlined, color: Colors.white),
                label: const Text(
                  'Simpan & Sesuaikan Stok Gudang',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Riwayat Penyesuaian Stock Opname',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final opnameList = _store.stockHistory
                    .where((h) => h['jenis_mutasi'] == 'Penyesuaian')
                    .toList();
                if (opnameList.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Belum ada riwayat stock opname.',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: opnameList.length,
                  itemBuilder: (context, index) {
                    final op = opnameList[index];
                    final sys =
                        double.tryParse(op['stok_sebelum'].toString()) ?? 0.0;
                    final phy =
                        double.tryParse((op['stok_nyata'] ?? op['stok_sesudah']).toString()) ?? 0.0;
                    final diff =
                        double.tryParse((op['selisih'] ?? (phy - sys)).toString()) ?? 0.0;
                    final unit = (op['satuan'] ?? 'kg').toString();
                    final isSurplus = diff >= 0;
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
                                  (op['nama_bahan'] ?? '-').toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  'Sistem: ${_store.formatQuantity(sys, unit)} → Fisik: ${_store.formatQuantity(phy, unit)}',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.textBrown),
                                ),
                                Text(
                                  '${op['keterangan'] ?? '-'} • ${op['dicatat_oleh_nama'] ?? '-'} (${op['waktu_mutasi'] ?? ''})',
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSurplus
                                  ? AppColors.softGreen
                                  : AppColors.softRed,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${isSurplus ? '+' : '-'}${_store.formatQuantity(diff.abs(), unit)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSurplus ? Colors.green : Colors.red,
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
