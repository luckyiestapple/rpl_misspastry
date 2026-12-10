import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/order_tracking_stepper.dart';
import '../../widgets/pastry_ui.dart';
import '../auth/login_screen.dart';
import 'nampan_order_screen.dart';
import 'semua_kue_screen.dart';
import 'snack_box_order_screen.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedIndex = 0;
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

  Future<void> _showQrisPaymentDialog({
    required String orderId,
    required int amount,
  }) async {
    bool isPaying = false;
    Uint8List? proofBytes;
    String proofFileName = '';
    String proofMime = 'png';
    final picker = ImagePicker();

    String buildQrisPayload() {
      final amtStr = amount.toString();
      final amtTag = '54${amtStr.length.toString().padLeft(2, '0')}$amtStr';
      final refTag =
          '01${orderId.length.toString().padLeft(2, '0')}$orderId';
      final addTag =
          '62${refTag.length.toString().padLeft(2, '0')}$refTag';
      return '00020101021226620014ID.CO.QRIS.WWW01189360091431020030040215ID10200300405060303UME51440014ID.CO.QRIS.WWW0215ID10200300405060303UME520454625303360${amtTag}5802ID5921MISS PASTRY PATISSERIE6005MEDAN${addTag}6304B1A2';
    }

    Future<void> pickProofImage(
        BuildContext sheetCtx, StateSetter setSheetState) async {
      try {
        final picked = await picker.pickImage(source: ImageSource.gallery);
        if (picked == null) return;
        final bytes = await picked.readAsBytes();
        final lower = picked.name.toLowerCase();
        final mime = lower.endsWith('.jpg') || lower.endsWith('.jpeg')
            ? 'jpeg'
            : lower.endsWith('.webp')
                ? 'webp'
                : 'png';
        setSheetState(() {
          proofBytes = bytes;
          proofFileName = picked.name;
          proofMime = mime;
        });
      } catch (e) {
        if (!sheetCtx.mounted) return;
        ScaffoldMessenger.of(sheetCtx).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka pemilih gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.9,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, 12, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pembayaran QRIS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          'Scan lalu unggah screenshot bukti bayar',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textBrown,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: isPaying ? null : () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD32F2F),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'QRIS',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'QR Code Standar Nasional',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textBrown,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(Icons.verified_user_outlined,
                                      size: 18, color: AppColors.primary),
                                ],
                              ),
                              const Divider(
                                  height: 20, color: AppColors.border),
                              const Text(
                                'MISS PASTRY PATISSERIE',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'NMID: ID1020030040506 • $orderId',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textBrown,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.border, width: 1.5),
                                ),
                                child: QrImageView(
                                  data: buildQrisPayload(),
                                  version: QrVersions.auto,
                                  size: 185,
                                  backgroundColor: Colors.white,
                                  eyeStyle: const QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: AppColors.textDark,
                                  ),
                                  dataModuleStyle: const QrDataModuleStyle(
                                    dataModuleShape: QrDataModuleShape.square,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'SATU QRIS UNTUK SEMUA',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: AppColors.textBrown,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.center,
                                children: [
                                  _QrisChannelChip(label: 'GoPay'),
                                  _QrisChannelChip(label: 'OVO'),
                                  _QrisChannelChip(label: 'DANA'),
                                  _QrisChannelChip(label: 'ShopeePay'),
                                  _QrisChannelChip(label: 'm-Banking'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Pembayaran',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                _store.formatRupiah(amount),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: proofBytes != null
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Bukti Pembayaran (Screenshot)',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Jika sudah membayar via QRIS, klik tombol di bawah untuk unggah screenshot bukti transaksi.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textBrown,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (proofBytes == null)
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.background,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16, horizontal: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    onPressed: isPaying
                                        ? null
                                        : () => pickProofImage(ctx, setSheetState),
                                    icon: const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 24,
                                        color: AppColors.primary),
                                    label: const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pilih Screenshot Bukti Bayar',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        Text(
                                          'Format JPG / PNG / WEBP',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textBrown,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.memory(
                                        proofBytes!,
                                        width: double.infinity,
                                        height: 160,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.check_circle,
                                            size: 16, color: Colors.green),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            proofFileName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: isPaying
                                              ? null
                                              : () => pickProofImage(
                                                  ctx, setSheetState),
                                          child: const Text('Ganti'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isPaying
                        ? null
                        : () async {
                            if (proofBytes == null) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Mohon unggah screenshot bukti pembayaran terlebih dahulu.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            setSheetState(() => isPaying = true);
                            final dataUri =
                                'data:image/$proofMime;base64,${base64Encode(proofBytes!)}';
                            final res = await _store.payOrder(
                              orderId,
                              metodePembayaran: 'QRIS',
                              nominal: amount,
                              buktiPembayaran: dataUri,
                            );
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  res['message'] ??
                                      'Bukti pembayaran QRIS terkirim',
                                ),
                                backgroundColor: res['success'] == true
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          },
                    icon: isPaying
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline,
                            color: Colors.white),
                    label: Text(
                      isPaying
                          ? 'Mengirim Bukti...'
                          : 'Kirim Bukti Pembayaran',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: TextButton(
                    onPressed: isPaying ? null : () => Navigator.pop(ctx),
                    child: const Text('Bayar Nanti'),
                  ),
                ),
              ],
            ),
          ),
        ),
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
      metodePembayaran: 'QRIS',
    );

    if (!mounted) return;
    if (res['success'] == true) {
      final data = res['data'] is Map ? res['data'] as Map : null;
      final idPesanan = data?['id_pesanan'];
      final totalTransaksi =
          double.tryParse((data?['total_transaksi'] ?? 0).toString())?.toInt() ??
              0;
      setState(() {
        _checkoutNotesController.clear();
        _selectedIndex = 2;
      });
      if (idPesanan != null) {
        await _showQrisPaymentDialog(
          orderId: 'ORD-$idPesanan',
          amount: totalTransaksi,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Pesanan berhasil dibuat! Silakan selesaikan pembayaran QRIS.'),
            backgroundColor: Colors.green,
          ),
        );
      }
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
                    'Pesanan sudah siap! Teruskan kode ini ke driver untuk dicocokkan saat pengambilan.',
                    style: TextStyle(fontSize: 10, color: AppColors.textBrown),
                  )
                else
                  const Text(
                    'Kode antrian otomatis pesanan Anda. Teruskan ke driver saat pesanan siap diambil.',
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
    final driverCtrl = TextEditingController(
      text: (initialOrder['namaDriver'] ?? initialOrder['namaKurir'] ?? '')
          .toString(),
    );
    bool isSavingDriver = false;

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
            return AnimatedBuilder(
              animation: _store,
              builder: (ctx, _) {
                final order = _store.orders.firstWhere(
                  (o) => o['id'] == initialOrder['id'],
                  orElse: () => initialOrder,
                );
                final status = order['status'] as String;
                final kodeAntrian =
                    (order['kodeAntrian'] ?? '').toString().trim();
                final savedDriver =
                    (order['namaDriver'] ?? order['namaKurir'] ?? '')
                        .toString()
                        .trim();
                final canInputDriver =
                    status != 'Dalam Pengiriman' && status != 'Selesai';
                final canMarkCourier = status == 'Pesanan Siap';
                final canConfirmReceived = (status == 'Dalam Pengiriman' ||
                        status == 'Pesanan Siap') &&
                    order['isReceivedConfirmed'] != true;

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    20,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
                  ),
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
                    if (savedDriver.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.delivery_dining,
                                color: Colors.green, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Driver / Kurir: $savedDriver',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.green),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (canInputDriver) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.delivery_dining,
                                    size: 18, color: AppColors.primary),
                                SizedBox(width: 8),
                                Text(
                                  'Info Driver / Kurir Pengambil',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Masukkan nama driver (opsional aplikasi/plat) agar langsung tersinkron ke toko saat pengambilan.',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.textBrown),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: driverCtrl,
                              decoration: InputDecoration(
                                labelText: 'Nama Driver / Kurir',
                                hintText:
                                    'Contoh: Budi - Gojek (BK 1234 AB)',
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.background,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 42,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: isSavingDriver
                                    ? null
                                    : () async {
                                        final nama = driverCtrl.text.trim();
                                        if (nama.length < 2) {
                                          ScaffoldMessenger.of(ctx)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Nama driver / kurir wajib diisi.'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                          return;
                                        }
                                        setSheetState(
                                            () => isSavingDriver = true);
                                        final res = await _store.saveDriverInfo(
                                          orderId: order['id'] as String,
                                          namaDriver: nama,
                                        );
                                        if (!ctx.mounted) return;
                                        setSheetState(
                                            () => isSavingDriver = false);
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(
                                            content: Text(res['message'] ??
                                                'Info driver disimpan'),
                                            backgroundColor:
                                                res['success'] == true
                                                    ? Colors.green
                                                    : Colors.red,
                                          ),
                                        );
                                      },
                                icon: isSavingDriver
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.save_outlined,
                                        color: Colors.white, size: 16),
                                label: Text(
                                  isSavingDriver
                                      ? 'Menyimpan...'
                                      : 'Simpan Info Driver',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                            ),
                          ],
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
                          'Status Pembayaran: Belum Lunas (QRIS). Scan QRIS Miss Pastry atau tunggu konfirmasi kasir.',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showQrisPaymentDialog(
                              orderId: order['id'] as String,
                              amount: order['totalPrice'] as int,
                            );
                          },
                          icon: const Icon(Icons.qr_code_2, color: Colors.white),
                          label: const Text('Bayar via QRIS'),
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
      },
    ).whenComplete(driverCtrl.dispose);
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo, selamat datang',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textBrown,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Mau pesan apa hari ini?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Pilih jenis pesanan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          _buildOrderTypeCard(
            title: 'Nampan',
            subtitle: 'Sedang ±36 pcs\nBesar ±56 pcs',
            badgeText: 'Pilih hingga 4 macam',
            imagePath: 'assets/images/nampan_besar.jpg',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NampanOrderScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _buildOrderTypeCard(
            title: 'Snack Box',
            subtitle: 'Isi 2, 3, atau 4 macam',
            badgeText: 'Pilih isi sendiri',
            imagePath: 'assets/images/snackbox_2_3.jpg',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SnackBoxOrderScreen()),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SemuaKueScreen()),
              ),
              icon: const Icon(Icons.grid_view_rounded, size: 18),
              label: const Text('Lihat Semua Kue & Satuan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTypeCard({
    required String title,
    required String subtitle,
    required String badgeText,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildPastryPhoto(
                imagePath,
                networkUrl: DummyDataStore.resolveCakeNetworkUrl(imagePath),
                width: 92,
                height: 92,
                fallback: Container(
                  width: 92,
                  height: 92,
                  color: AppColors.warmPeach,
                  child: const Icon(Icons.cake,
                      size: 36, color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.textBrown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 22,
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.qr_code_2,
                      color: AppColors.primary, size: 26),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Metode Pembayaran: QRIS',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'Scan kode QRIS Miss Pastry setelah membuat pesanan',
                        style:
                            TextStyle(fontSize: 11, color: AppColors.textBrown),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                      if ((order['namaDriver'] ?? order['namaKurir'] ?? '')
                          .toString()
                          .trim()
                          .isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.delivery_dining,
                                  color: Colors.green, size: 15),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Driver: ${(order['namaDriver'] ?? order['namaKurir']).toString()}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (status != 'Dalam Pengiriman' &&
                          status != 'Selesai')
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => _showOrderTrackingSheet(order),
                              icon: const Icon(Icons.delivery_dining, size: 15),
                              label: const Text(
                                'Input Nama Driver / Kurir',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        ),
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

class _QrisChannelChip extends StatelessWidget {
  final String label;

  const _QrisChannelChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
