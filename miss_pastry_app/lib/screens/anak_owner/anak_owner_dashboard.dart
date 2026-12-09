import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/pastry_ui.dart';
import '../auth/login_screen.dart';

class AnakOwnerDashboard extends StatefulWidget {
  const AnakOwnerDashboard({super.key});

  @override
  State<AnakOwnerDashboard> createState() => _AnakOwnerDashboardState();
}

class _AnakOwnerDashboardState extends State<AnakOwnerDashboard> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedIndex = 0;
  final List<int> _tabHistory = [0];
  final TextEditingController _queueCodeController = TextEditingController();
  final TextEditingController _driverNameController = TextEditingController();

  void _selectTab(int idx) {
    if (idx == _selectedIndex) return;
    setState(() {
      _selectedIndex = idx;
      if (_tabHistory.isEmpty || _tabHistory.last != idx) {
        _tabHistory.add(idx);
      }
    });
  }

  Future<void> _handleBackNavigation() async {
    if (_selectedIndex != 0) {
      setState(() {
        if (_tabHistory.length > 1) {
          _tabHistory.removeLast();
          _selectedIndex = _tabHistory.last;
        } else {
          _tabHistory
            ..clear()
            ..add(0);
          _selectedIndex = 0;
        }
      });
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kembali ke Halaman Login?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          'Anda sedang berada di Beranda Anak Owner. Keluar dan kembali ke halaman login?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Kembali',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      _store.stopAutoRefresh();
      await ApiService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    _store.startAutoRefresh();
  }

  @override
  void dispose() {
    _store.stopAutoRefresh();
    _store.removeListener(_onStoreChanged);
    _queueCodeController.dispose();
    _driverNameController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  // ==========================================================
  // REVISI POIN 1: FORM INPUT PESANAN MANUAL (OFFLINE / KASIR)
  // ==========================================================
  void _showManualOrderModal() {
    if (_store.products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada produk tersedia.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final notesController = TextEditingController();
    String selectedProductId = _store.products.first['id'] as String;
    int qty = 1;
    String deliveryMethod = 'Ambil di Toko';
    String paymentStatus = 'LUNAS';
    DateTime needDate = DateTime.now().add(const Duration(days: 1));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final productObj = _store.products
                .firstWhere((p) => p['id'] == selectedProductId);
            final unitPrice = productObj['price'] as int;
            final selectedProduct = productObj['name'] as String;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Input Pesanan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const Text(
                      'Catat pesanan pelanggan yang datang langsung ke toko.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Pelanggan',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'No. WhatsApp / HP',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedProductId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Pilih Produk Kue',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _store.products
                          .map((p) => DropdownMenuItem<String>(
                                value: p['id'] as String,
                                child: Text(
                                  '${p['name']} (${_store.formatRupiah(p['price'] as int)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedProductId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Jumlah Pesanan:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        IconButton(
                          onPressed: qty > 1
                              ? () => setModalState(() => qty--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$qty',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        IconButton(
                          onPressed: () => setModalState(() => qty++),
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: deliveryMethod,
                      decoration: InputDecoration(
                        labelText: 'Metode Pengambilan',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'Ambil di Toko',
                            child: Text('Ambil di Toko (Walk-in)')),
                        DropdownMenuItem(
                            value: 'Dikirim Kurir',
                            child: Text('Dikirim Kurir')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => deliveryMethod = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: paymentStatus,
                      decoration: InputDecoration(
                        labelText: 'Status Pembayaran Awal',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'LUNAS', child: Text('Sudah Dibayar (Lunas)')),
                        DropdownMenuItem(
                            value: 'BELUM_LUNAS',
                            child: Text('Belum Lunas')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => paymentStatus = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: needDate,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setModalState(() => needDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tanggal Kebutuhan',
                                style: TextStyle(fontSize: 13)),
                            Text(
                              '${needDate.year}-${needDate.month.toString().padLeft(2, '0')}-${needDate.day.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: 'Catatan Pesanan (Opsional)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Pembayaran:',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            _store.formatRupiah(unitPrice * qty),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: () async {
                          if (nameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nama pelanggan wajib diisi.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final tglKebutuhan =
                              '${needDate.year}-${needDate.month.toString().padLeft(2, '0')}-${needDate.day.toString().padLeft(2, '0')}';
                          final res = await _store.addManualOrder(
                            namaPelanggan: nameController.text.trim(),
                            noTelepon: phoneController.text.trim(),
                            idProduk: int.parse(selectedProductId),
                            jumlah: qty,
                            tanggalKebutuhan: tglKebutuhan,
                            statusPembayaran: paymentStatus,
                            catatan:
                                '$deliveryMethod${notesController.text.trim().isEmpty ? '' : ' - ${notesController.text.trim()}'}',
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res['success'] == true
                                  ? 'Pesanan $selectedProduct (${qty}x) berhasil dicatat!'
                                  : (res['message'] ?? 'Gagal mencatat pesanan')),
                              backgroundColor: res['success'] == true
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          );
                        },
                        child: const Text(
                          'Simpan Pesanan',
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
            );
          },
        );
      },
    );
  }

  // ==========================================================
  // REVISI POIN 4: MULAI PRODUKSI & POTONG STOK OTOMATIS
  // ==========================================================
  Future<void> _handleStartProduction(Map<String, dynamic> order) async {
    final result = await _store.startProduction(order['id'] as String);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] as String),
        backgroundColor:
            (result['success'] == true) ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handleCompleteProduction(Map<String, dynamic> order) async {
    final rawOrderId = order['rawId']?.toString();
    final prod = _store.productions.cast<Map<String, dynamic>?>().firstWhere(
          (p) => p?['id_pesanan']?.toString() == rawOrderId,
          orElse: () => null,
        );
    if (prod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mulai produksi terlebih dahulu (validasi H-1).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final idProduksi = int.parse(prod['id_produksi'].toString());
    final detail = await _store.fetchProductionDetail(idProduksi);
    if (!mounted) return;

    final rawList = (detail?['pemakaian_bahan'] as List?)?.isNotEmpty == true
        ? (detail!['pemakaian_bahan'] as List)
        : ((detail?['takaran_awal_resep'] as List?) ?? []);

    final controllers = <int, TextEditingController>{};
    final itemsMeta = <Map<String, dynamic>>[];
    for (final item in rawList) {
      final m = Map<String, dynamic>.from(item as Map);
      final idBahan = int.parse(m['id_bahan'].toString());
      final qty = double.tryParse(m['jumlah_digunakan'].toString()) ?? 0.0;
      controllers[idBahan] = TextEditingController(
        text: qty == qty.roundToDouble() ? qty.toInt().toString() : qty.toString(),
      );
      itemsMeta.add(m);
    }
    final catatanCtrl = TextEditingController(
      text: detail?['catatan_kebutuhan_manual']?.toString() ?? '',
    );

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sesuaikan Takaran & Selesaikan Produksi',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Takaran awal diambil dari resep. Ubah jika ada penyesuaian (tidak mengubah resep induk):',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              if (itemsMeta.isEmpty)
                const Text(
                  'Produk ini belum terhubung ke resep. Stok tidak terpotong otomatis.',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                )
              else
                ...itemsMeta.map((m) {
                  final idBahan = int.parse(m['id_bahan'].toString());
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: controllers[idBahan],
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText:
                            '${m['nama_bahan']} (${m['satuan'] ?? 'g'})',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              TextField(
                controller: catatanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan Kebutuhan / Produksi (Opsional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Selesaikan & Potong Stok',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final pemakaianPayload = itemsMeta.map((m) {
      final idBahan = int.parse(m['id_bahan'].toString());
      final qty = double.tryParse(controllers[idBahan]!.text.trim()) ?? 0.0;
      return {
        'id_bahan': idBahan,
        'jumlah_digunakan': qty,
        'satuan': m['satuan'] ?? 'g',
      };
    }).toList();

    final res = await _store.completeProduction(
      idProduksi,
      pemakaian: pemakaianPayload,
      catatan: catatanCtrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Produksi selesai'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
    );
  }

  String _resolveOrderQueueCode(Map<String, dynamic> order) {
    final kode = (order['kodeAntrian'] ?? '').toString().trim();
    if (kode.isNotEmpty) return kode;
    final rawId = int.tryParse((order['rawId'] ?? '').toString());
    if (rawId != null) {
      return 'ANT-${rawId.toString().padLeft(3, '0')}';
    }
    return '';
  }

  void _selectOrderForQuickPanel(Map<String, dynamic> order) {
    final kode = _resolveOrderQueueCode(order);
    final driver =
        (order['namaDriver'] ?? order['namaKurir'] ?? '').toString().trim();
    setState(() {
      _queueCodeController.text = kode;
      _driverNameController.text = driver;
    });
  }

  Future<void> _submitQuickQueueVerification() async {
    final kode = _queueCodeController.text.trim();
    final readyForDriver = _store.orders
        .where((o) =>
            o['status'] == 'Pesanan Siap' || o['status'] == 'Kurir Dipesan')
        .toList();

    Map<String, dynamic>? targetOrder;
    if (kode.isNotEmpty) {
      targetOrder = _store.findOrderByQueueCode(kode);
      if (targetOrder == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kode antrian "$kode" tidak ditemukan.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    } else if (readyForDriver.isNotEmpty) {
      targetOrder = readyForDriver.first;
      _selectOrderForQuickPanel(targetOrder);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada pesanan siap diambil driver saat ini.'),
        ),
      );
      return;
    }

    await _showConfirmQueueDialog(
      targetOrder,
      overrideDriver: _driverNameController.text.trim(),
    );
  }

  Future<void> _showConfirmQueueDialog(
    Map<String, dynamic> order, {
    String? overrideDriver,
  }) async {
    final kode = _resolveOrderQueueCode(order);
    final customerDriver =
        (order['namaDriver'] ?? order['namaKurir'] ?? '').toString().trim();
    final initialDriver = (overrideDriver != null && overrideDriver.isNotEmpty)
        ? overrideDriver
        : customerDriver;
    final driverCtrl = TextEditingController(text: initialDriver);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.verified_user_outlined, color: Colors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Konfirmasi Serah Terima',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kode Antrian',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textBrown),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.softGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            kode.isNotEmpty ? kode : '-',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Text(
                      'Nama Pemesan: ${order['customerName']} - ${order['id']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daftar Item: ${order['qty']}x ${order['productName']}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textBrown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      customerDriver.isNotEmpty
                          ? 'Nama Driver (dari Customer): $customerDriver'
                          : 'Nama Driver: Menunggu input / isi manual di bawah',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: customerDriver.isNotEmpty
                            ? Colors.green
                            : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: driverCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Driver / Kurir (Opsional jika belum diisi)',
                  hintText: 'Contoh: Budi - Gojek',
                  prefixIcon: const Icon(Icons.delivery_dining),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softAmber,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Pastikan kode antrian dan nama driver sesuai sebelum menyerahkan pesanan.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Ya, Konfirmasi & Serahkan',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    final finalDriver = driverCtrl.text.trim();
    driverCtrl.dispose();
    if (confirm != true) return;

    final res = await _store.confirmQueueCodeByDriver(
      kodeAntrian: kode,
      orderId: order['id'] as String,
      namaKurir: finalDriver,
    );
    if (!mounted) return;
    if (res['success'] == true) {
      _queueCodeController.clear();
      _driverNameController.clear();
      setState(() {});
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res['message'] ??
              'Pesanan berhasil dikonfirmasi & diserahkan ke driver.',
        ),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      _buildOrdersTab(),
      _buildProductionTab(),
      _buildStockTab(),
    ];
    final subtitles = [
      'Beranda Anak Owner',
      'Pesanan & Kode Antrian Driver',
      'Dapur & Produksi H-1',
      'Stok Bahan Baku',
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PastryAppBar(
          title: 'Miss Pastry',
          subtitle: subtitles[_selectedIndex],
          showBrandIcon: true,
          leading: IconButton(
            tooltip: _selectedIndex == 0 ? 'Kembali' : 'Kembali ke sebelumnya',
            icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
            onPressed: _handleBackNavigation,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.textBrown),
              onPressed: () async {
                _store.stopAutoRefresh();
                await ApiService.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long), label: 'Pesanan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.kitchen), label: 'Produksi'),
            BottomNavigationBarItem(
                icon: Icon(Icons.inventory), label: 'Stok'),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // TAB 0: BERANDA ANAK OWNER
  // ==========================================================
  Widget _buildHomeTab() {
    final queueOrders = _store.orders
        .where((o) =>
            o['status'] == 'Dibayar' ||
            o['status'] == 'Menunggu Konfirmasi' ||
            o['status'] == 'Dalam Produksi')
        .toList();
    final readyForDriverOrders = _store.orders
        .where((o) =>
            o['status'] == 'Pesanan Siap' || o['status'] == 'Kurir Dipesan')
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.warmCardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.creamSurface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: const Center(
                    child: Text('RM',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Raka Melati',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.warmPeach,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('Anak Owner',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text('Fokus Dapur, Produksi & Verifikasi Driver',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textBrown)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PastryHeroBanner(
            eyebrow: 'Antrean Produksi Aktif',
            title: '${queueOrders.length} Pesanan Diproses',
            subtitle:
                '${readyForDriverOrders.length} pesanan siap diambil driver • ${_store.orders.length} total order',
            icon: Icons.bakery_dining,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _showManualOrderModal,
              icon: const Icon(Icons.point_of_sale, color: Colors.white),
              label: const Text(
                'Input Pesanan Pelanggan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Akses Cepat Produksi & Stok
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectTab(2),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppTheme.warmCardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.creamSurface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.kitchen,
                              color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(height: 10),
                        const Text('Produksi\nDapur H-1',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        const Text('Cek takaran & proses',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.textBrown)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _selectTab(3),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppTheme.warmCardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.creamSurface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.inventory_2_outlined,
                              color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(height: 10),
                        const Text('Lihat Stok\nBahan Baku',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        const Text('Pantau ketersediaan',
                            style: TextStyle(
                                fontSize: 10, color: AppColors.textBrown)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (readyForDriverOrders.isNotEmpty) ...[
            InkWell(
              onTap: () => _selectTab(1),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: Colors.green.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code_scanner, color: Colors.green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${readyForDriverOrders.length} Pesanan Siap Diambil Driver',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green),
                          ),
                          const Text(
                            'Ketuk untuk konfirmasi kode antrian saat driver datang.',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textBrown),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.green),
                  ],
                ),
              ),
            ),
          ],

          if (_store.openComplaintsCount > 0) ...[
            InkWell(
              onTap: () => _selectTab(1),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softAmber,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.report_outlined, color: Colors.orange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${_store.openComplaintsCount} komplain pelanggan masuk (cek di tab Pesanan).',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const Text(
            'Antrean Produksi H-1',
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
            itemCount: queueOrders.length,
            itemBuilder: (context, index) =>
                _buildProductionCard(queueOrders[index]),
          ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 1: KONFIRMASI KODE ANTRIAN DRIVER, INPUT MANUAL & PESANAN
  // ==========================================================
  Widget _buildOrdersTab() {
    final readyForDriver = _store.orders
        .where((o) =>
            o['status'] == 'Pesanan Siap' || o['status'] == 'Kurir Dipesan')
        .toList();
    final matchedOrder = _store.findOrderByQueueCode(_queueCodeController.text);

    return RefreshIndicator(
      onRefresh: _store.refreshRealtimeData,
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
                border: Border.all(color: Colors.green.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.confirmation_number, color: Colors.green),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Konfirmasi Kode Antrian Driver',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ketuk kartu pesanan di bawah untuk mengisi otomatis, atau langsung tekan Verifikasi & Serahkan.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _queueCodeController,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Kode Antrian Pesanan (Otomatis / Opsional)',
                      hintText: 'Ketuk kartu di bawah atau ketik ANT-005',
                      prefixIcon: const Icon(Icons.qr_code_2),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (_queueCodeController.text.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    if (matchedOrder != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (matchedOrder['status'] == 'Pesanan Siap' ||
                                  matchedOrder['status'] == 'Kurir Dipesan')
                              ? AppColors.softGreen
                              : AppColors.softAmber,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${matchedOrder['kodeAntrian'].toString().isNotEmpty ? matchedOrder['kodeAntrian'] : matchedOrder['id']} • ${matchedOrder['customerName']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            Text(
                              '${matchedOrder['qty']}x ${matchedOrder['productName']} (${matchedOrder['status']})',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      )
                    else
                      const Text(
                        'Kode antrian belum ditemukan di daftar pesanan.',
                        style: TextStyle(fontSize: 11, color: Colors.red),
                      ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: _driverNameController,
                    decoration: InputDecoration(
                      labelText:
                          'Nama Driver / Kurir (Auto-fill / Cadangan Manual)',
                      hintText: 'Terisi otomatis dari customer atau isi manual',
                      prefixIcon: const Icon(Icons.delivery_dining),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _submitQuickQueueVerification,
                      icon: const Icon(Icons.verified_outlined,
                          color: Colors.white, size: 18),
                      label: const Text(
                        'Verifikasi & Serahkan ke Driver',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
            if (readyForDriver.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                'Pesanan Siap Diambil Driver',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: readyForDriver.length,
                itemBuilder: (context, index) {
                  final order = readyForDriver[index];
                  final kode = _resolveOrderQueueCode(order);
                  final driverName =
                      (order['namaDriver'] ?? order['namaKurir'] ?? '')
                          .toString()
                          .trim();
                  return InkWell(
                    onTap: () => _selectOrderForQuickPanel(order),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softGreen,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${order['id']} • ${order['customerName']}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                              ),
                              if (kode.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: Colors.green
                                            .withValues(alpha: 0.35)),
                                  ),
                                  child: Text(
                                    kode,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.green),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${order['qty']}x ${order['productName']}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.delivery_dining,
                                size: 15,
                                color: driverName.isNotEmpty
                                    ? Colors.green
                                    : Colors.orange.shade800,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  driverName.isNotEmpty
                                      ? 'Driver: $driverName'
                                      : 'Menunggu nama driver dari customer',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: driverName.isNotEmpty
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    fontStyle: driverName.isNotEmpty
                                        ? FontStyle.normal
                                        : FontStyle.italic,
                                    color: driverName.isNotEmpty
                                        ? Colors.green.shade800
                                        : Colors.orange.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                _selectOrderForQuickPanel(order);
                                _showConfirmQueueDialog(order);
                              },
                              icon: const Icon(Icons.verified_outlined,
                                  color: Colors.white, size: 16),
                              label: const Text(
                                'Verifikasi & Serahkan',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Semua Daftar Pesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _store.orders.length,
              itemBuilder: (context, index) {
                final order = _store.orders[index];
                final status = order['status'] as String;
                final kodeAntrian =
                    (order['kodeAntrian'] ?? '').toString().trim();
                final isReadyForDriver =
                    status == 'Pesanan Siap' || status == 'Kurir Dipesan';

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
                              '${order['id']} • ${order['customerName']}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          Text(
                            order['source'] as String,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Text(
                        '${order['qty']}x ${order['productName']} (${order['deliveryMethod']})',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      if ((order['notes'] ?? '').toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Isi / Catatan: ${order['notes']}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textBrown,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isReadyForDriver || status == 'Selesai'
                                  ? AppColors.softGreen
                                  : status == 'Dalam Pengiriman'
                                      ? Colors.blue.withValues(alpha: 0.12)
                                      : AppColors.softAmber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              status == 'Dalam Pengiriman'
                                  ? 'Selesai / Diambil Driver'
                                  : status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isReadyForDriver || status == 'Selesai'
                                    ? Colors.green
                                    : status == 'Dalam Pengiriman'
                                        ? Colors.blue
                                        : Colors.orange,
                              ),
                            ),
                          ),
                          if (kodeAntrian.isNotEmpty)
                            Text(
                              'Kode: $kodeAntrian',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                        ],
                      ),
                      if ((order['namaDriver'] ?? order['namaKurir'] ?? '')
                          .toString()
                          .trim()
                          .isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Driver: ${(order['namaDriver'] ?? order['namaKurir']).toString()}'
                          '${(order['waktuSerahTerima'] ?? '').toString().trim().isNotEmpty ? ' • Diserahkan: ${order['waktuSerahTerima']}' : ''}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                      if (isReadyForDriver) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => _showConfirmQueueDialog(order),
                            icon: const Icon(Icons.verified_outlined,
                                color: Colors.white, size: 16),
                            label: const Text(
                              'Verifikasi & Serahkan',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                      if (order['paymentStatus'] == 'BELUM_LUNAS') ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final res = await _store
                                  .confirmOrderPaid(order['id'] as String);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(res['message'] ?? 'Lunas'),
                                  backgroundColor: res['success'] == true
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              );
                            },
                            icon: const Icon(Icons.payments_outlined, size: 16),
                            label: const Text('Konfirmasi Pembayaran Lunas',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          const Text(
            'Komplain Pelanggan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _store.complaints.length,
            itemBuilder: (context, index) {
              final c = _store.complaints[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c['category']} • ${c['orderId']} (${c['customerName']})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(c['message'] as String,
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('Status: ${c['status']}',
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey)),
                    if (c['status'] != 'Selesai') ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () async {
                            await _store.updateComplaint(
                              c['id'].toString(),
                              statusKomplain: 'Selesai',
                              tanggapan: 'Ditindaklanjuti oleh Kasir/Admin.',
                            );
                          },
                          child: const Text('Tandai Selesai',
                              style: TextStyle(fontSize: 11)),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 70),
        ],
      ),
      ),
    );
  }

  // ==========================================================
  // TAB 2: PRODUKSI DAPUR & OTOMATISASI POTONG STOK (POIN 4)
  // ==========================================================
  Widget _buildProductionTab() {
    final prodList = _store.orders
        .where((o) =>
            o['status'] != 'Selesai' && o['status'] != 'Siap Diambil/Dikirim')
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Produksi & Takaran Resep',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final res = await _store.resetDailyProduction();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res['message'] ?? 'Reset harian selesai'),
                      backgroundColor:
                          res['success'] == true ? Colors.green : Colors.red,
                    ),
                  );
                },
                icon: const Icon(Icons.refresh, size: 18),
                label:
                    const Text('Reset Harian', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (prodList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Semua antrean produksi selesai!',
                    style: TextStyle(color: Colors.grey)),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: prodList.length,
              itemBuilder: (context, index) =>
                  _buildProductionCard(prodList[index]),
            ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 3: STOK GUDANG, WASTE & STOCK OPNAME (POIN 5)
  // ==========================================================
  Widget _buildStockTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softAmber,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Mode Lihat Saja: Penambahan, penyesuaian, dan stock opname bahan baku hanya dapat dilakukan oleh Owner.',
              style: TextStyle(fontSize: 11, color: Colors.orange),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Stok Bahan Baku Saat Ini',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _store.ingredients.length,
            itemBuilder: (context, index) {
              final ing = _store.ingredients[index];
              final stock = (ing['stock'] as num).toDouble();
              final minStock = (ing['minStock'] as num).toDouble();
              final unit = ing['unit'] as String;
              final isLow = stock <= minStock;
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
                      child: Text(
                        ing['name'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isLow ? AppColors.softRed : AppColors.softGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _store.formatQuantity(stock, unit),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isLow ? Colors.red : Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }

  Widget _buildProductionCard(Map<String, dynamic> order) {
    final productName = order['productName'] as String;
    final qty = order['qty'] as int;
    final status = order['status'] as String;
    final isInProduction = status == 'Dalam Produksi';
    final recipeIdx = _store.recipes.indexWhere(
      (r) => (r['productName'] as String).toLowerCase() == productName.toLowerCase(),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$qty x $productName',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      '${order['customerName']} • ${order['scheduleTime']}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isInProduction
                      ? AppColors.softAmber
                      : AppColors.accent.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isInProduction ? Colors.orange : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (recipeIdx != -1) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kebutuhan Bahan (Otomatis Terpotong):',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBrown),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: (_store.recipes[recipeIdx]['ingredients']
                            as List<dynamic>)
                        .map((ing) {
                      final totalReq = (ing['qty'] as num).toDouble() * qty;
                      return Text(
                        '• ${ing['name']}: ${_store.formatQuantity(totalReq, ing['unit'] as String)}',
                        style: const TextStyle(fontSize: 10),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (!isInProduction)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => _handleStartProduction(order),
                icon: const Icon(Icons.play_arrow,
                    color: Colors.white, size: 18),
                label: const Text(
                  'Mulai Produksi (Potong Stok Otomatis)',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => _handleCompleteProduction(order),
                icon: const Icon(Icons.check_circle_outline,
                    color: Colors.white, size: 18),
                label: const Text(
                  'Selesaikan Produksi (Potong Stok)',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
