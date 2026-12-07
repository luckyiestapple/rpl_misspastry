import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/order_tracking_stepper.dart';
import '../../widgets/pastry_ui.dart';
import '../auth/login_screen.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedIndex = 0;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  String _selectedDeliveryMethod = 'Dikirim Kurir';
  DateTime _selectedNeedDate = DateTime.now().add(const Duration(days: 1));
  final TextEditingController _checkoutNotesController = TextEditingController();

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
    _checkoutNotesController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _addToCart(Map<String, dynamic> product) async {
    final res = await _store.addToCart(product, jumlah: 1);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res['success'] == true
              ? '${product['name']} ditambahkan ke keranjang'
              : (res['message'] ?? 'Gagal menambahkan ke keranjang'),
        ),
        backgroundColor:
            res['success'] == true ? AppColors.primary : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _checkoutCart() async {
    if (_store.cart.isEmpty) return;

    final tglKebutuhan =
        '${_selectedNeedDate.year}-${_selectedNeedDate.month.toString().padLeft(2, '0')}-${_selectedNeedDate.day.toString().padLeft(2, '0')}';

    final res = await _store.checkoutCart(
      tanggalKebutuhan: tglKebutuhan,
      catatanPesanan: _checkoutNotesController.text.trim().isEmpty
          ? _selectedDeliveryMethod
          : '$_selectedDeliveryMethod - ${_checkoutNotesController.text.trim()}',
      metodePembayaran: 'TRANSFER',
    );

    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _checkoutNotesController.clear();
        _selectedIndex = 2;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Pesanan berhasil dibuat! Pantau statusnya di halaman Pelacakan.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal membuat pesanan.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================================
  // REVISI POIN 2: HALAMAN DETAIL & PELACAKAN PESANAN (STEPPER VERTIKAL)
  // ==========================================================
  Widget _buildQueueCodeBanner(String kodeAntrian, String status) {
    final isReady = status == 'Pesanan Siap' || status == 'Kurir Dipesan';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isReady ? AppColors.softGreen : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isReady
              ? Colors.green.withValues(alpha: 0.4)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            color: isReady ? Colors.green : AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReady
                      ? 'Kode Antrian Pengambilan (Untuk Driver)'
                      : 'Kode Antrian Pesanan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isReady ? Colors.green.shade800 : AppColors.textBrown,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  kodeAntrian,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                    color: isReady ? Colors.green.shade900 : AppColors.textDark,
                  ),
                ),
                if (isReady)
                  const Text(
                    'Pesanan sudah selesai dibuat! Berikan kode ini ke driver untuk verifikasi di toko.',
                    style: TextStyle(fontSize: 10, color: AppColors.textBrown),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderTrackingSheet(Map<String, dynamic> initialOrder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: _store,
          builder: (ctx, _) {
            final order = _store.orders.firstWhere(
              (o) => o['id'] == initialOrder['id'],
              orElse: () => initialOrder,
            );
            final status = order['status'] as String;
            final kodeAntrian = (order['kodeAntrian'] ?? '').toString().trim();
            final canMarkCourier = status == 'Pesanan Siap';
            final canConfirmReceived = (status == 'Dalam Pengiriman' ||
                    status == 'Pesanan Siap') &&
                order['isReceivedConfirmed'] != true;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status & Pelacakan Pesanan',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              '${order['id']} • ${order['deliveryMethod']}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textBrown),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order['qty']}x ${order['productName']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total: ${_store.formatRupiah(order['totalPrice'] as int)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          ),
                          if ((order['notes'] as String).isNotEmpty)
                            Text(
                              'Catatan: ${order['notes']}',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey),
                            ),
                        ],
                      ),
                    ),
                    if (kodeAntrian.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildQueueCodeBanner(kodeAntrian, status),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: OrderTrackingStepper(
                        currentStatus: status,
                        deliveryMethod: order['deliveryMethod'] as String,
                        updatedAt: order['updatedAt'] as String,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (order['namaKurir'] != null &&
                        order['namaKurir'].toString().isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Kurir: ${order['namaKurir']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (order['paymentStatus'] == 'BELUM_LUNAS') ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.softAmber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Status Pembayaran: Belum Lunas (Menunggu konfirmasi manual oleh Owner/Kasir).',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (canMarkCourier) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: () async {
                            final res = await _store
                                .markCourierOrdered(order['id'] as String);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    res['message'] ?? 'Status diperbarui'),
                                backgroundColor: res['success'] == true
                                    ? Colors.blue
                                    : Colors.red,
                              ),
                            );
                          },
                          icon:
                              const Icon(Icons.local_taxi, color: Colors.white),
                          label: const Text(
                            'Kurir Sudah Dipesan',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (canConfirmReceived)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: () async {
                            final res = await _store
                                .confirmOrderReceived(order['id'] as String);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res['message'] ??
                                    'Terima kasih! Pesanan telah dikonfirmasi diterima.'),
                                backgroundColor: res['success'] == true
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline,
                              color: Colors.white),
                          label: const Text(
                            'Pesanan Diterima',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24)),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showComplaintDialog(order);
                        },
                        icon: const Icon(Icons.report_problem_outlined,
                            color: AppColors.primary),
                        label: const Text(
                          'Komplain / Lapor Masalah',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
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
  // REVISI POIN 3: FORM KOMPLAIN / LAPOR MASALAH CUSTOMER
  // ==========================================================
  void _showComplaintDialog(Map<String, dynamic> order) {
    String selectedCategory = 'Kue Rusak';
    final messageController = TextEditingController();
    final categories = [
      'Kue Rusak',
      'Terlambat',
      'Pesanan Tidak Sesuai',
      'Lainnya',
    ];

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
                          'Komplain / Lapor Masalah',
                          style: TextStyle(
                            fontSize: 17,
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
                    Text(
                      'Pesanan ${order['id']} — ${order['qty']}x ${order['productName']}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textBrown),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Kategori Keluhan',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: messageController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Jelaskan masalah yang Anda alami',
                        hintText:
                            'Contoh: Krim kue meleleh saat diterima atau pengiriman terlambat...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24)),
                        ),
                        onPressed: () async {
                          if (messageController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Mohon isi keterangan keluhan Anda.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final res = await _store.submitComplaint(
                            orderId: order['id'] as String,
                            category: selectedCategory,
                            message: messageController.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res['message'] ??
                                  'Laporan masalah diproses'),
                              backgroundColor: res['success'] == true
                                  ? AppColors.primary
                                  : Colors.red,
                            ),
                          );
                        },
                        child: const Text(
                          'Kirim Laporan Masalah',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildCatalogTab(),
      _buildCartTab(),
      _buildOrdersTab(),
      _buildProfileTab(),
    ];

    final cartTotalQty = _store.cartTotalQty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PastryAppBar(
        title: 'Miss Pastry',
        subtitle: 'Halo, Teman Manis! Mau pesan kue apa hari ini? 🥐',
        showBrandIcon: true,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: AppColors.textDark),
                onPressed: () => setState(() => _selectedIndex = 1),
              ),
              if (cartTotalQty > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      '$cartTotalQty',
                      style:
                          const TextStyle(fontSize: 9, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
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
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (idx) => setState(() => _selectedIndex = idx),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: 'Keranjang'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt), label: 'Pesanan'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 0: KATALOG KUE CUSTOMER
  // ==========================================================
  Widget _buildCatalogTab() {
    final filteredProducts = _store.products.where((p) {
      final matchesCat =
          _selectedCategory == 'Semua' || p['category'] == _selectedCategory;
      final matchesSearch = (p['name'] as String)
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    final categories = ['Semua', 'Pastry', 'Kue Tart', 'Roti'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Cari croissant, tart buah...',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PROMO SPESIAL',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                    Text('Diskon 15%',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    Text('Kue Tart Spesial',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                    SizedBox(height: 8),
                    Text('Kode: MANIS15',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            backgroundColor: Colors.white24)),
                  ],
                ),
                Icon(Icons.cake, size: 60, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilihan Terlezat Hari Ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _selectedCategory = 'Semua';
                  _searchQuery = '';
                }),
                child: const Text('Lihat Semua',
                    style: TextStyle(fontSize: 12, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) =>
                _buildProductCard(filteredProducts[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Container(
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
          Container(
            height: 98,
            decoration: BoxDecoration(
              color: product['color'] as Color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Center(
                child: Icon(Icons.cake, size: 46, color: Colors.white)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: AppColors.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product['desc'] as String,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _store.formatRupiah(product['price'] as int),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      InkWell(
                        onTap: () => _addToCart(product),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add_shopping_cart,
                              color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 1: KERANJANG BELANJA & CHECKOUT
  // ==========================================================
  Widget _buildCartTab() {
    final total = _store.cartTotal;

    if (_store.cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_cart_outlined,
                  size: 64, color: AppColors.secondary),
              const SizedBox(height: 12),
              const Text(
                'Keranjang masih kosong',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih kue favorit Anda di halaman Beranda terlebih dahulu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                onPressed: () => setState(() => _selectedIndex = 0),
                child: const Text('Lihat Katalog Kue',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keranjang Belanja',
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
            itemCount: _store.cart.length,
            itemBuilder: (context, index) {
              final item = _store.cart[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: item['color'] as Color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.cake, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            _store.formatRupiah(item['price'] as int),
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: () {
                        _store.updateCartQty(
                          item['id_detail_keranjang'],
                          (item['qty'] as int) - 1,
                        );
                      },
                    ),
                    Text('${item['qty']}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          size: 20, color: AppColors.primary),
                      onPressed: () {
                        _store.updateCartQty(
                          item['id_detail_keranjang'],
                          (item['qty'] as int) + 1,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedNeedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                setState(() => _selectedNeedDate = picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 18, color: AppColors.primary),
                      SizedBox(width: 10),
                      Text('Tanggal Kebutuhan Kue',
                          style: TextStyle(fontSize: 13)),
                    ],
                  ),
                  Text(
                    '${_selectedNeedDate.year}-${_selectedNeedDate.month.toString().padLeft(2, '0')}-${_selectedNeedDate.day.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedDeliveryMethod,
            decoration: InputDecoration(
              labelText: 'Metode Penerimaan',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            items: const [
              DropdownMenuItem(
                  value: 'Dikirim Kurir', child: Text('Dikirim Kurir')),
              DropdownMenuItem(
                  value: 'Ambil di Toko', child: Text('Ambil di Toko')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedDeliveryMethod = val);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _checkoutNotesController,
            decoration: InputDecoration(
              labelText: 'Catatan Pesanan / Ucapan Kartu',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Pembayaran',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      _store.formatRupiah(total),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: _checkoutCart,
                    child: const Text(
                      'Buat Pesanan Sekarang',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 2: PESANAN, PELACAKAN STEPPER, KONFIRMASI & KOMPLAIN (POIN 2 & 3)
  // ==========================================================
  Widget _buildOrdersTab() {
    return RefreshIndicator(
      onRefresh: _store.refreshRealtimeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status & Riwayat Pesanan Saya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const Text(
              'Status & kode antrian diperbarui otomatis saat Owner menyelesaikan pesanan',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _store.orders.length,
              itemBuilder: (context, index) {
                final order = _store.orders[index];
                final status = order['status'] as String;
                final kodeAntrian =
                    (order['kodeAntrian'] ?? '').toString().trim();
                final canMarkCourier = status == 'Pesanan Siap';
                final canConfirmReceived = (status == 'Dalam Pengiriman' ||
                        status == 'Pesanan Siap') &&
                    order['isReceivedConfirmed'] != true;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order['id'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textBrown,
                                fontSize: 12),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: status == 'Selesai' ||
                                      status == 'Pesanan Siap'
                                  ? AppColors.softGreen
                                  : AppColors.accent.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: status == 'Selesai' ||
                                        status == 'Pesanan Siap'
                                    ? Colors.green
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${order['qty']}x ${order['productName']}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        '${order['deliveryMethod']} • ${_store.formatRupiah(order['totalPrice'] as int)}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      if (kodeAntrian.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildQueueCodeBanner(kodeAntrian, status),
                      ],
                      if (order['isReceivedConfirmed'] == true)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Colors.green, size: 15),
                              SizedBox(width: 4),
                              Text(
                                'Anda telah mengonfirmasi pesanan diterima',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: () => _showOrderTrackingSheet(order),
                          icon: const Icon(Icons.local_shipping_outlined,
                              color: Colors.white, size: 15),
                          label: const Text('Lacak Pesanan',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 11)),
                        ),
                        if (canMarkCourier)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: () async {
                              final res = await _store
                                  .markCourierOrdered(order['id'] as String);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      res['message'] ?? 'Status diperbarui'),
                                  backgroundColor: res['success'] == true
                                      ? Colors.blue
                                      : Colors.red,
                                ),
                              );
                            },
                            icon: const Icon(Icons.local_taxi,
                                color: Colors.white, size: 15),
                            label: const Text('Kurir Dipesan',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11)),
                          ),
                        if (canConfirmReceived)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: () async {
                              final res = await _store
                                  .confirmOrderReceived(order['id'] as String);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(res['message'] ??
                                      'Terima kasih! Pesanan dikonfirmasi telah diterima.'),
                                  backgroundColor: res['success'] == true
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              );
                            },
                            icon: const Icon(Icons.check,
                                color: Colors.white, size: 15),
                            label: const Text('Pesanan Diterima',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11)),
                          ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.secondary),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: () => _showComplaintDialog(order),
                          icon: const Icon(Icons.report_problem_outlined,
                              color: AppColors.primary, size: 15),
                          label: const Text('Komplain / Lapor Masalah',
                              style: TextStyle(
                                  color: AppColors.primary, fontSize: 11)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          if (_store.complaints.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Riwayat Laporan / Komplain Saya',
              style: TextStyle(
                fontSize: 15,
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
                final isResolved = c['status'] == 'Selesai';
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${c['category']} • ${c['orderId']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: AppColors.primary),
                          ),
                          Text(
                            c['status'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isResolved ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(c['message'] as String,
                          style: const TextStyle(fontSize: 12)),
                      if ((c['reply'] as String).isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Balasan Toko: ${c['reply']}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
      ),
    );
  }

  // ==========================================================
  // TAB 3: PROFIL CUSTOMER
  // ==========================================================
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.accent,
                  child: Text('CW',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 22)),
                ),
                const SizedBox(height: 12),
                const Text('Clara Wijaya',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const Text('customer@gmail.com • 0811-2233-4455',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      _store.stopAutoRefresh();
                      await ApiService.logout();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout, color: AppColors.primary),
                    label: const Text('Keluar Akun',
                        style: TextStyle(color: AppColors.primary)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
