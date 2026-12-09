import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/pastry_ui.dart';

/// Halaman Sisa Produksi / Waste (2 Tab: Penyesuaian Bahan Rusak & Kue Gagal Produksi).
/// Hanya dapat diakses oleh OWNER atau ANAK_OWNER yang diberi izin eksplisit (FR-03).
class SisaProduksiScreen extends StatefulWidget {
  const SisaProduksiScreen({super.key});

  @override
  State<SisaProduksiScreen> createState() => _SisaProduksiScreenState();
}

class _SisaProduksiScreenState extends State<SisaProduksiScreen>
    with SingleTickerProviderStateMixin {
  final DummyDataStore _store = DummyDataStore.instance;
  late TabController _tabController;

  // State Tab 1: Penyesuaian Bahan Rusak
  String? _selectedIngredientId;
  String _selectedIngredientReason = 'Bahan Kedaluwarsa / Busuk';
  final TextEditingController _wasteQtyController = TextEditingController();
  final TextEditingController _wasteDetailController = TextEditingController();
  bool _isSubmittingWaste = false;

  // State Tab 2: Kue Gagal Produksi
  String? _selectedProductionKey;
  String _selectedFailUnit = 'pcs';
  String _selectedFailReason = 'Kue Gosong di Oven';
  final TextEditingController _failQtyController = TextEditingController();
  final TextEditingController _failDetailController = TextEditingController();
  bool _isSubmittingFail = false;

  static const List<String> _ingredientReasons = [
    'Bahan Kedaluwarsa / Busuk',
    'Tumpah / Rusak di Dapur',
    'Susut Penyimpanan',
    'Lainnya',
  ];

  static const List<String> _failReasons = [
    'Kue Gosong di Oven',
    'Adonan Gagal Produksi',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (_store.ingredients.isNotEmpty) {
      _selectedIngredientId = _store.ingredients.first['id'].toString();
    }
    _initDefaultProductionSelection();
    _store.addListener(_onStoreChanged);
    _refreshFromServer();
  }

  Future<void> _refreshFromServer() async {
    await _store.fetchIngredients();
    await _store.fetchProductions();
    await _store.fetchStockHistory();
    if (!mounted) return;
    setState(() {
      if (_selectedIngredientId == null && _store.ingredients.isNotEmpty) {
        _selectedIngredientId = _store.ingredients.first['id'].toString();
      }
      _initDefaultProductionSelection();
    });
  }

  void _initDefaultProductionSelection() {
    final options = _productionTargetOptions();
    if (options.isNotEmpty &&
        (_selectedProductionKey == null ||
            !options.any((o) => o['key'] == _selectedProductionKey))) {
      _selectedProductionKey = options.first['key'] as String;
    }
  }

  List<Map<String, dynamic>> _productionTargetOptions() {
    final List<Map<String, dynamic>> options = [];
    for (final pr in _store.productions) {
      final idProd = int.tryParse(pr['id_produksi']?.toString() ?? '');
      final nama = (pr['nama_kue'] ?? pr['produk_ringkasan'] ?? 'Produksi #$idProd')
          .toString();
      final tgl = (pr['tanggal_produksi_h1'] ?? '').toString();
      options.add({
        'key': 'prod_$idProd',
        'id_produksi': idProd,
        'id_produk': null,
        'nama_kue': nama,
        'label': 'Jadwal #$idProd: $nama ($tgl)',
      });
    }
    for (final p in _store.products) {
      final idProduk = int.tryParse(p['id']?.toString() ?? '');
      final nama = (p['name'] ?? '-').toString();
      options.add({
        'key': 'produk_$idProduk',
        'id_produksi': null,
        'id_produk': idProduk,
        'nama_kue': nama,
        'label': 'Produk Kue: $nama',
      });
    }
    return options;
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _tabController.dispose();
    _wasteQtyController.dispose();
    _wasteDetailController.dispose();
    _failQtyController.dispose();
    _failDetailController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _submitIngredientWaste() async {
    if (_store.ingredients.isEmpty || _selectedIngredientId == null) return;
    final selectedIng = _store.ingredients.firstWhere(
      (i) => i['id'].toString() == _selectedIngredientId,
      orElse: () => _store.ingredients.first,
    );
    final availableStock = (selectedIng['stock'] as num).toDouble();
    final unit = (selectedIng['unit'] ?? 'kg').toString();

    final qty =
        double.tryParse(_wasteQtyController.text.trim().replaceAll(',', '.')) ??
            0.0;
    if (qty <= 0) {
      _showSnack('Jumlah terbuang harus lebih dari 0.', isError: true);
      return;
    }
    if (qty > availableStock) {
      _showSnack(
        'Jumlah terbuang melebihi stok tersedia (${_store.formatQuantity(availableStock, unit)}).',
        isError: true,
      );
      return;
    }

    final detail = _wasteDetailController.text.trim();
    if (detail.isEmpty) {
      _showSnack('Keterangan detail wajib diisi.', isError: true);
      return;
    }

    final combinedNote = '$_selectedIngredientReason - $detail';

    setState(() => _isSubmittingWaste = true);
    final res = await _store.recordStockAdjustment(
      ingredientId: selectedIng['id'].toString(),
      qty: qty,
      inputUnit: unit,
      tipe: 'KELEBIHAN_PEMAKAIAN',
      keterangan: combinedNote,
    );
    if (!mounted) return;
    setState(() => _isSubmittingWaste = false);

    if (res['success'] == true) {
      _wasteQtyController.clear();
      _wasteDetailController.clear();
    }
    _showSnack(
      res['message'] ?? 'Penyesuaian diproses',
      isError: res['success'] != true,
    );
  }

  Future<void> _submitFailedProduction() async {
    final options = _productionTargetOptions();
    if (options.isEmpty || _selectedProductionKey == null) {
      _showSnack('Belum ada jadwal produksi atau produk kue.', isError: true);
      return;
    }
    final target = options.firstWhere(
      (o) => o['key'] == _selectedProductionKey,
      orElse: () => options.first,
    );

    final qty =
        double.tryParse(_failQtyController.text.trim().replaceAll(',', '.')) ??
            0.0;
    if (qty <= 0) {
      _showSnack('Jumlah gagal produksi harus lebih dari 0.', isError: true);
      return;
    }

    final detail = _failDetailController.text.trim();
    if (detail.isEmpty) {
      _showSnack(
        _selectedFailReason == 'Lainnya'
            ? 'Tuliskan penyebab lainnya secara spesifik (wajib).'
            : 'Keterangan detail wajib diisi.',
        isError: true,
      );
      return;
    }

    final combinedNote = '$_selectedFailReason - $detail';

    setState(() => _isSubmittingFail = true);
    final res = await _store.recordFailedProduction(
      idProduksi: target['id_produksi'] as int?,
      idProduk: target['id_produk'] as int?,
      namaKue: target['nama_kue'] as String,
      jumlahGagal: qty,
      satuan: _selectedFailUnit,
      keterangan: combinedNote,
    );
    if (!mounted) return;
    setState(() => _isSubmittingFail = false);

    if (res['success'] == true) {
      _failQtyController.clear();
      _failDetailController.clear();
    }
    _showSnack(
      res['message'] ?? 'Log kegagalan produksi diproses',
      isError: res['success'] != true,
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_store.canManageWaste) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const PastryAppBar(
          title: 'Sisa Produksi / Waste',
          subtitle: 'Penyesuaian bahan rusak & log kue gagal',
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 52, color: AppColors.primary),
                SizedBox(height: 12),
                Text(
                  'Akses Ditolak (FR-03)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'Halaman ini hanya dapat diakses oleh Owner atau Anak Owner yang diberi izin eksplisit.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textBrown),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PastryAppBar(
        title: 'Sisa Produksi / Waste',
        subtitle: 'Penyesuaian bahan rusak & log kue gagal',
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textBrown,
              indicatorColor: AppColors.primary,
              labelStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Penyesuaian Bahan Rusak'),
                Tab(text: 'Kue Gagal Produksi'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabBahanRusak(),
                _buildTabKueGagal(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBahanRusak() {
    if (_store.ingredients.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada data bahan baku.',
          style: TextStyle(color: AppColors.textBrown),
        ),
      );
    }

    final selectedIng = _store.ingredients.firstWhere(
      (i) => i['id'].toString() == _selectedIngredientId,
      orElse: () => _store.ingredients.first,
    );
    _selectedIngredientId = selectedIng['id'].toString();
    final lockedUnit = (selectedIng['unit'] ?? 'kg').toString();
    final isLainnya = _selectedIngredientReason == 'Lainnya';

    final adjustmentLogs = _store.stockHistory.where((h) {
      final isOpname = h['stok_nyata'] != null || h['selisih'] != null;
      if (isOpname) return false;
      return h['jenis_mutasi'] == 'Penyesuaian' ||
          h['jenis_mutasi'] == 'Keluar';
    }).toList();

    return RefreshIndicator(
      onRefresh: _refreshFromServer,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catat Bahan Baku Rusak (Sebelum Produksi)',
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
                    decoration: const InputDecoration(
                      labelText: 'Bahan Baku',
                    ),
                    items: _store.ingredients.map((ing) {
                      final stockText = _store.formatQuantity(
                        (ing['stock'] as num).toDouble(),
                        ing['unit'].toString(),
                      );
                      return DropdownMenuItem<String>(
                        value: ing['id'].toString(),
                        child: Text(
                          '${ing['name']} (Sisa: $stockText)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedIngredientId = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _wasteQtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Terbuang',
                            hintText: 'Contoh: 0.5',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('unit_$lockedUnit'),
                          initialValue: lockedUnit,
                          readOnly: true,
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Satuan',
                            suffixIcon: Icon(Icons.lock_outline, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedIngredientReason,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Penyebab',
                    ),
                    items: _ingredientReasons
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedIngredientReason = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _wasteDetailController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: isLainnya
                          ? 'Tuliskan penyebab lainnya secara spesifik (wajib)'
                          : 'Keterangan Detail (Wajib)',
                      hintText: isLainnya
                          ? 'Tuliskan penyebab lainnya secara spesifik (wajib)'
                          : 'Contoh: Tepung menggumpal karena lembab',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed:
                          _isSubmittingWaste ? null : _submitIngredientWaste,
                      icon: _isSubmittingWaste
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_sweep_outlined,
                              color: Colors.white),
                      label: Text(
                        _isSubmittingWaste
                            ? 'Menyimpan...'
                            : 'Simpan Penyesuaian & Kurangi Stok',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Riwayat Penyesuaian Bahan Rusak (Live Server)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            _buildHistoryList(
              items: adjustmentLogs,
              emptyText: 'Belum ada riwayat penyesuaian bahan rusak.',
              badgeColor: AppColors.softRed,
              badgeTextColor: Colors.red,
              prefix: '-',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabKueGagal() {
    final options = _productionTargetOptions();
    if (options.isNotEmpty &&
        (_selectedProductionKey == null ||
            !options.any((o) => o['key'] == _selectedProductionKey))) {
      _selectedProductionKey = options.first['key'] as String;
    }

    final isLainnya = _selectedFailReason == 'Lainnya';
    final failLogs = _store.stockHistory
        .where((h) => h['jenis_mutasi'] == 'Gagal Produksi')
        .toList();

    return RefreshIndicator(
      onRefresh: _refreshFromServer,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catat Kue Gagal Produksi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Mencatat log kegagalan produksi tanpa memotong ulang stok bahan baku mentah.',
                    style: TextStyle(fontSize: 11, color: AppColors.textBrown),
                  ),
                  const SizedBox(height: 12),
                  if (options.isEmpty)
                    const Text(
                      'Belum ada jadwal produksi atau produk kue.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _selectedProductionKey,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Jadwal Produksi / Produk Kue',
                      ),
                      items: options
                          .map((o) => DropdownMenuItem<String>(
                                value: o['key'] as String,
                                child: Text(
                                  o['label'] as String,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedProductionKey = val);
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _failQtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Gagal',
                            hintText: 'Contoh: 5',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedFailUnit,
                          decoration: const InputDecoration(
                            labelText: 'Satuan',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'pcs', child: Text('pcs')),
                            DropdownMenuItem(
                                value: 'loyang', child: Text('loyang')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedFailUnit = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedFailReason,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Penyebab',
                    ),
                    items: _failReasons
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedFailReason = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _failDetailController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: isLainnya
                          ? 'Tuliskan penyebab lainnya secara spesifik (wajib)'
                          : 'Keterangan Detail (Wajib)',
                      hintText: isLainnya
                          ? 'Tuliskan penyebab lainnya secara spesifik (wajib)'
                          : 'Contoh: Suhu oven terlalu tinggi pada rak bawah',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed:
                          _isSubmittingFail ? null : _submitFailedProduction,
                      icon: _isSubmittingFail
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.report_problem_outlined,
                              color: Colors.white),
                      label: Text(
                        _isSubmittingFail
                            ? 'Menyimpan...'
                            : 'Catat Log Kue Gagal Produksi',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Riwayat Kue Gagal Produksi (Live Server)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            _buildHistoryList(
              items: failLogs,
              emptyText: 'Belum ada riwayat kue gagal produksi.',
              badgeColor: AppColors.softAmber,
              badgeTextColor: Colors.orange.shade800,
              prefix: '',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList({
    required List<Map<String, dynamic>> items,
    required String emptyText,
    required Color badgeColor,
    required Color badgeTextColor,
    required String prefix,
  }) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          emptyText,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final log = items[index];
        final qty =
            double.tryParse(log['jumlah_perubahan'].toString()) ?? 0.0;
        final unit = (log['satuan'] ?? 'pcs').toString();
        final qtyStr = _store.formatQuantity(qty, unit);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (log['nama_bahan'] ?? '-').toString(),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${log['keterangan'] ?? '-'}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textBrown),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${log['dicatat_oleh_nama'] ?? '-'} • ${log['waktu_mutasi'] ?? ''}',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$prefix$qtyStr',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
