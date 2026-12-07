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

  Future<void> _addToCart(
    Map<String, dynamic> product, {
    int jumlah = 1,
    String catatanItem = '',
  }) async {
    final res = await _store.addToCart(
      product,
      jumlah: jumlah,
      catatanItem: catatanItem,
    );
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

  void _onProductTap(Map<String, dynamic> product) {
    final cfg = DummyDataStore.packageConfigForProduct(product);
    if (cfg['isCustomizable'] == true) {
      _showPackageCakePickerSheet(product, cfg);
    } else {
      _addToCart(product);
    }
  }

  String _formatPackageCakeSummary(
    Map<String, dynamic> cfg,
    List<String> selectedCakes,
  ) {
    if (selectedCakes.isEmpty) return '';
    final isExact = cfg['isExactKinds'] == true;
    final totalPieces = cfg['totalPieces'] as int;
    final packageType = cfg['packageType'] as String;

    if (isExact) {
      return '$packageType: ${selectedCakes.join(', ')}';
    }

    final count = selectedCakes.length;
    final basePerKind = totalPieces ~/ count;
    final remainder = totalPieces % count;
    final parts = <String>[];
    for (int i = 0; i < count; i++) {
      final pcs = basePerKind + (i < remainder ? 1 : 0);
      parts.add('${selectedCakes[i]} ($pcs)');
    }
    return '$packageType ($totalPieces pcs, $count macam): ${parts.join(', ')}';
  }

  Widget _buildPastryPhoto(
    String assetPath, {
    required String networkUrl,
    double? width,
    double? height,
    required Widget fallback,
  }) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.network(
        networkUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        headers: const {'ngrok-skip-browser-warning': 'true'},
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }

  void _showPackageCakePickerSheet(
    Map<String, dynamic> product,
    Map<String, dynamic> cfg,
  ) {
    final int minKinds = cfg['minKinds'] as int;
    final int maxKinds = cfg['maxKinds'] as int;
    final int totalPieces = cfg['totalPieces'] as int;
    final bool isExact = cfg['isExactKinds'] == true;
    final List<String> selectedCakes = [];
    int qty = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isValidCount = selectedCakes.length >= minKinds &&
                selectedCakes.length <= maxKinds;
            final summary = _formatPackageCakeSummary(cfg, selectedCakes);

            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.86,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _buildPastryPhoto(
                            DummyDataStore.resolveProductAsset(product),
                            networkUrl:
                                DummyDataStore.resolveProductNetworkUrl(product),
                            width: 56,
                            height: 56,
                            fallback: Container(
                              width: 56,
                              height: 56,
                              color: AppColors.warmPeach,
                              child: const Icon(Icons.cake,
                                  color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                _store.formatRupiah(product['price'] as int),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.logoCream.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isExact
                                  ? 'Pilih tepat $maxKinds macam kue untuk snackbox ini.'
                                  : 'Pilih 1–$maxKinds macam kue (total ±$totalPieces kue).',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.logoInk,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isValidCount
                                  ? AppColors.softGreen
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${selectedCakes.length}/$maxKinds macam',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isValidCount
                                    ? Colors.green
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: DummyDataStore.officialCakeChoices.length,
                        itemBuilder: (context, index) {
                          final cake =
                              DummyDataStore.officialCakeChoices[index];
                          final cakeName = cake['name']!;
                          final isSelected = selectedCakes.contains(cakeName);

                          return InkWell(
                            onTap: () {
                              if (isSelected) {
                                setSheetState(
                                    () => selectedCakes.remove(cakeName));
                              } else {
                                if (selectedCakes.length >= maxKinds) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          'Maksimal $maxKinds macam kue untuk paket ini.'),
                                      backgroundColor: Colors.orange,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                  return;
                                }
                                setSheetState(
                                    () => selectedCakes.add(cakeName));
                              }
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.creamSurface
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: _buildPastryPhoto(
                                      cake['image']!,
                                      networkUrl:
                                          DummyDataStore.resolveCakeNetworkUrl(
                                              cake['image']!),
                                      width: 48,
                                      height: 48,
                                      fallback: Container(
                                        width: 48,
                                        height: 48,
                                        color: AppColors.warmPeach,
                                        child: const Icon(Icons.cake,
                                            color: AppColors.primary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cakeName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          cake['desc']!,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textBrown,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle
                                        : Icons.add_circle_outline,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.secondary,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          summary,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Jumlah Paket:',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: qty > 1
                              ? () => setSheetState(() => qty--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$qty',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        IconButton(
                          onPressed: () => setSheetState(() => qty++),
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppColors.primary),
                        ),
                        const Spacer(),
                        Text(
                          _store.formatRupiah((product['price'] as int) * qty),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isValidCount
                              ? AppColors.primary
                              : Colors.grey.shade400,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24)),
                        ),
                        onPressed: isValidCount
                            ? () async {
                                Navigator.pop(ctx);
                                await _addToCart(
                                  product,
                                  jumlah: qty,
                                  catatanItem: summary,
                                );
                              }
                            : () {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isExact
                                          ? 'Pilih tepat $maxKinds macam kue terlebih dahulu.'
                                          : 'Pilih minimal 1 dan maksimal $maxKinds macam kue.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              },
                        icon: const Icon(Icons.add_shopping_cart,
                            color: Colors.white, size: 18),
                        label: const Text(
                          'Masukkan ke Keranjang',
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
    final q = _searchQuery.toLowerCase();
    final filteredProducts = _store.products.where((p) {
      final cat = (p['category'] ?? '').toString().toLowerCase();
      final matchesCat = _selectedCategory == 'Semua' ||
          cat == _selectedCategory.toLowerCase();
      final matchesSearch = q.isEmpty ||
          (p['name'] as String).toLowerCase().contains(q) ||
          (p['desc'] as String).toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();

    final filteredCakes = DummyDataStore.officialCakeChoices.where((c) {
      if (q.isEmpty) return true;
      return c['name']!.toLowerCase().contains(q) ||
          c['desc']!.toLowerCase().contains(q);
    }).toList();

    final categories = ['Semua', 'Nampan', 'Cake Tray', 'Snackbox', 'Pudding'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Cari Nampan, Cake Tray, Snackbox, Eclair, Pie...',
              filled: true,
              fillColor: Colors.white,
              prefixIcon:
                  const Icon(Icons.search, color: AppColors.textBrown),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const PastryHeroBanner(
            eyebrow: 'Miss Pastry • Rumah Kue',
            title: 'Nampan, Tray & Snackbox',
            subtitle:
                'Pilih hingga 4 macam kue favorit (Nampan Sedang 36 kue, Nampan Besar 56 kue, atau Snackbox 2–4 isi).',
            icon: Icons.bakery_dining,
          ),
          const SizedBox(height: 18),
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
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : AppColors.textBrown,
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
          PastrySectionHeader(
            title: 'Pilihan Paket & Menu',
            subtitle: 'Ketuk Nampan / Cake Tray / Snackbox untuk pilih isi kue',
            trailing: TextButton(
              onPressed: () => setState(() {
                _selectedCategory = 'Semua';
                _searchQuery = '';
              }),
              child: const Text('Lihat Semua',
                  style: TextStyle(fontSize: 12, color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.66,
            ),
            itemBuilder: (context, index) =>
                _buildProductCard(filteredProducts[index]),
          ),
          const SizedBox(height: 24),
          const PastrySectionHeader(
            title: 'Daftar 10 Kue Pilihan Miss Pastry',
            subtitle: 'Tersedia untuk isian Nampan, Cake Tray & Snackbox',
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredCakes.length,
            itemBuilder: (context, index) {
              final cake = filteredCakes[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: AppTheme.warmCardDecoration(radius: 14),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _buildPastryPhoto(
                        cake['image']!,
                        networkUrl:
                            DummyDataStore.resolveCakeNetworkUrl(cake['image']!),
                        width: 54,
                        height: 54,
                        fallback: Container(
                          width: 54,
                          height: 54,
                          color: AppColors.warmPeach,
                          child:
                              const Icon(Icons.cake, color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cake['name']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cake['desc']!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textBrown,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final cfg = DummyDataStore.packageConfigForProduct(product);
    final isCustom = cfg['isCustomizable'] == true;

    return InkWell(
      onTap: () => _onProductTap(product),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: AppTheme.warmCardDecoration(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(17)),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildPastryPhoto(
                      DummyDataStore.resolveProductAsset(product),
                      networkUrl:
                          DummyDataStore.resolveProductNetworkUrl(product),
                      fallback: Container(
                        color:
                            (product['color'] as Color).withValues(alpha: 0.85),
                        child: const Center(
                          child: Icon(Icons.cake, size: 44, color: Colors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          (product['category'] ?? 'Kue').toString(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBrown,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textBrown),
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
                            fontSize: 12,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCustom ? 10 : 7,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: isCustom
                              ? const Text(
                                  'Pilih Kue',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : const Icon(Icons.add,
                                  color: Colors.white, size: 15),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildPastryPhoto(
                        DummyDataStore.resolveProductAsset(item),
                        networkUrl:
                            DummyDataStore.resolveProductNetworkUrl(item),
                        width: 52,
                        height: 52,
                        fallback: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: item['color'] as Color,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.cake, color: Colors.white),
                        ),
                      ),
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
                          if ((item['notes'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              item['notes'].toString(),
                              style: const TextStyle(
                                  fontSize: 10, color: AppColors.textBrown),
                            ),
                          ],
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
                      final navigator = Navigator.of(context);
                      _store.stopAutoRefresh();
                      await ApiService.logout();
                      if (!mounted) return;
                      navigator.pushAndRemoveUntil(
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
