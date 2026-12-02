import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/dummy_data_store.dart';
import '../auth/login_screen.dart';
import '../shared/stock_opname_screen.dart';
import 'sisa_produksi_screen.dart';

class AnakOwnerDashboard extends StatefulWidget {
  const AnakOwnerDashboard({super.key});

  @override
  State<AnakOwnerDashboard> createState() => _AnakOwnerDashboardState();
}

class _AnakOwnerDashboardState extends State<AnakOwnerDashboard> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  // ==========================================================
  // REVISI POIN 1: FORM INPUT PESANAN MANUAL (OFFLINE / KASIR)
  // ==========================================================
  void _showManualOrderModal() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final notesController = TextEditingController();
    String selectedProduct = _store.products.first['name'] as String;
    int qty = 1;
    String deliveryMethod = 'Ambil di Toko';
    String initialStatus = 'Dibayar';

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
                .firstWhere((p) => p['name'] == selectedProduct);
            final unitPrice = productObj['price'] as int;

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
                          'Input Pesanan Manual',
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
                      initialValue: selectedProduct,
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
                                value: p['name'] as String,
                                child: Text(
                                  '${p['name']} (${_store.formatRupiah(p['price'] as int)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedProduct = val);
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
                      initialValue: initialStatus,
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
                            value: 'Dibayar', child: Text('Sudah Dibayar (Lunas)')),
                        DropdownMenuItem(
                            value: 'Menunggu Konfirmasi',
                            child: Text('Menunggu Konfirmasi / DP')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => initialStatus = val);
                        }
                      },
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
                        onPressed: () {
                          if (nameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nama pelanggan wajib diisi.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // TODO: Integrasi API -> POST /api/orders/manual
                          _store.addManualOrCustomerOrder(
                            customerName: nameController.text.trim(),
                            phone: phoneController.text.trim().isEmpty
                                ? '-'
                                : phoneController.text.trim(),
                            productName: selectedProduct,
                            qty: qty,
                            unitPrice: unitPrice,
                            deliveryMethod: deliveryMethod,
                            initialStatus: initialStatus,
                            source: 'Manual Kasir',
                            notes: notesController.text.trim(),
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Pesanan manual $selectedProduct (${qty}x) berhasil dicatat!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: const Text(
                          'Simpan Pesanan Manual',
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
  void _handleStartProduction(Map<String, dynamic> order) {
    final result = _store.startProductionAndDeductStock(order['id'] as String);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] as String),
        backgroundColor:
            (result['success'] as bool) ? Colors.green : Colors.red,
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

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Miss Pastry',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                'Dapur & Produksi H-1',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.textBrown),
              onPressed: () async {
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
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          onPressed: _showManualOrderModal,
          icon: const Icon(Icons.add_circle_outline, color: Colors.white),
          label: const Text(
            'Input Pesanan Manual',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (idx) => setState(() => _selectedIndex = idx),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 10,
          unselectedFontSize: 10,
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.softGreen,
                  child: Text('RM',
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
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
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.softGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Anak Owner',
                              style: TextStyle(
                                  fontSize: 10, color: Colors.green)),
                        ),
                      ],
                    ),
                    const Text('Fokus Dapur Hari Ini',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Antrean Produksi Aktif',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 12)),
                    Text('${queueOrders.length} Pesanan Siap Diproses',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 16)),
                  ],
                ),
                ElevatedButton(
                  onPressed: _showManualOrderModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Pesanan Manual',
                      style: TextStyle(fontSize: 10, color: Colors.white)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Akses Cepat Waste & Stock Opname (Revisi Poin 5)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SisaProduksiScreen()),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.delete_sweep_outlined,
                            color: AppColors.primary),
                        SizedBox(height: 8),
                        Text('Sisa Produksi\n/ Waste',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Catat bahan gagal',
                            style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StockOpnameScreen(
                          actorLabel: 'Raka Melati (Anak Owner)',
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.fact_check_outlined,
                            color: AppColors.primary),
                        SizedBox(height: 8),
                        Text('Stock Opname\nGudang',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Cek stok fisik',
                            style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (_store.openComplaintsCount > 0) ...[
            InkWell(
              onTap: () => setState(() => _selectedIndex = 1),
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
  // TAB 1: PESANAN (INPUT MANUAL + UPDATE STATUS + KOMPLAIN)
  // ==========================================================
  Widget _buildOrdersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _showManualOrderModal,
              icon: const Icon(Icons.point_of_sale, color: AppColors.primary),
              label: const Text(
                'Input Pesanan Manual (Pelanggan Offline)',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Daftar Pesanan & Perbarui Status',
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
                        Text(
                          '${order['id']} • ${order['customerName']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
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
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: 'Status Pesanan',
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: DummyDataStore.orderStatuses
                          .map((s) => DropdownMenuItem(
                              value: s,
                              child:
                                  Text(s, style: const TextStyle(fontSize: 12))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null && val != status) {
                          if (val == 'Dalam Produksi' &&
                              order['isProductionDeducted'] != true) {
                            _handleStartProduction(order);
                          } else {
                            // TODO: Integrasi API -> PATCH /api/orders/{id}/status
                            _store.updateOrderStatus(
                                order['id'] as String, val);
                          }
                        }
                      },
                    ),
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
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SisaProduksiScreen()),
                  );
                },
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: const Text('Catat Waste', style: TextStyle(fontSize: 12)),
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
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SisaProduksiScreen()),
                    );
                  },
                  icon: const Icon(Icons.delete_sweep_outlined,
                      color: Colors.white, size: 16),
                  label: const Text('Sisa / Waste',
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StockOpnameScreen(
                          actorLabel: 'Raka Melati (Anak Owner)',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.fact_check_outlined, size: 16),
                  label: const Text('Stock Opname',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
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
                onPressed: () {
                  // TODO: Integrasi API -> PATCH /api/orders/{id}/status
                  _store.updateOrderStatus(
                    order['id'] as String,
                    'Siap Diambil/Dikirim',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Pesanan ${order['id']} selesai diproduksi & Siap Diambil/Dikirim!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline,
                    color: Colors.white, size: 18),
                label: const Text(
                  'Tandai Siap Diambil / Dikirim',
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
