import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/pastry_ui.dart';
import '../auth/login_screen.dart';
import '../anak_owner/sisa_produksi_screen.dart';
import '../shared/stock_opname_screen.dart';
import 'kelola_resep_screen.dart';
import 'pembelian_bahan_screen.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedIndex = 0;
  final List<int> _tabHistory = [0];
  bool _isLoadingReport = false;
  bool _isResettingOpname = false;

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _currentMonthIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  Future<void> _applyReportFilter(String filterType) async {
    if (_isLoadingReport) return;
    setState(() => _isLoadingReport = true);
    late final Map<String, dynamic> res;
    if (filterType == 'TODAY') {
      res = await _store.fetchFinanceReport(tanggal: _todayIso());
    } else if (filterType == 'MONTH') {
      res = await _store.fetchFinanceReport(bulan: _currentMonthIso());
    } else {
      res = await _store.fetchFinanceReport();
    }
    if (!mounted) return;
    setState(() => _isLoadingReport = false);
    if (res['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal memuat laporan'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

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
          'Anda sedang berada di Dashboard Owner. Keluar dan kembali ke halaman login?',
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
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _handleOrderReadyByOwner(Map<String, dynamic> order) async {
    final res = await _store.markOrderReadyByOwner(order['id'] as String);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Pesanan ditandai selesai dibuat.'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showManageProductsDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kelola Produk Kue',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary),
                      onPressed: () async {
                        final namaCtrl = TextEditingController();
                        final katCtrl = TextEditingController(text: 'Kue');
                        final hargaCtrl = TextEditingController();
                        final ok = await showDialog<bool>(
                          context: ctx,
                          builder: (dCtx) => AlertDialog(
                            title: const Text('Tambah Produk'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: namaCtrl,
                                  decoration: const InputDecoration(
                                      labelText: 'Nama Kue'),
                                ),
                                TextField(
                                  controller: katCtrl,
                                  decoration: const InputDecoration(
                                      labelText: 'Kategori'),
                                ),
                                TextField(
                                  controller: hargaCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration:
                                      const InputDecoration(labelText: 'Harga'),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx, false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(dCtx, true),
                                child: const Text('Simpan'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true && namaCtrl.text.trim().isNotEmpty) {
                          await _store.addProduct(
                            namaKue: namaCtrl.text.trim(),
                            kategori: katCtrl.text.trim().isEmpty
                                ? 'Kue'
                                : katCtrl.text.trim(),
                            harga: double.tryParse(hargaCtrl.text.trim()) ?? 0,
                          );
                          setSheetState(() {});
                        }
                      },
                      icon: const Icon(Icons.add, color: Colors.white, size: 16),
                      label: const Text('Tambah',
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: _store.products.length,
                    itemBuilder: (_, i) {
                      final p = _store.products[i];
                      final aktif = p['status'] == 'TERSEDIA';
                      return Card(
                        child: ListTile(
                          title: Text(p['name'] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(
                              '${p['category']} • ${_store.formatRupiah(p['price'] as int)} • ${p['status']}',
                              style: const TextStyle(fontSize: 11)),
                          trailing: IconButton(
                            tooltip:
                                aktif ? 'Nonaktifkan Produk' : 'Aktifkan Produk',
                            icon: Icon(
                              aktif ? Icons.cancel : Icons.check_circle,
                              color: aktif ? Colors.red : Colors.green,
                            ),
                            onPressed: () async {
                              if (aktif) {
                                await _store.deleteProduct(p['id'] as String);
                              } else {
                                await _store.updateProduct(
                                  p['id'] as String,
                                  namaKue: p['name'] as String,
                                  kategori: p['category'] as String,
                                  harga: (p['price'] as int).toDouble(),
                                  statusKetersediaan: 'TERSEDIA',
                                );
                              }
                              setSheetState(() {});
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAnakOwnerPermissionsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Izin Akses Anak Owner',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            child: _store.anakOwnerList.isEmpty
                ? const Text('Belum ada akun Anak Owner.')
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _store.anakOwnerList.map((u) {
                      final id = int.parse(u['id_pengguna'].toString());
                      final keuangan =
                          u['izin_akses_keuangan'].toString() == '1' ||
                              u['izin_akses_keuangan'] == true;
                      final resep = u['izin_lihat_resep'].toString() == '1' ||
                          u['izin_lihat_resep'] == true;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u['nama'].toString(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          SwitchListTile(
                            title: const Text('Lihat Laporan Keuangan',
                                style: TextStyle(fontSize: 12)),
                            value: keuangan,
                            onChanged: (v) async {
                              await _store.updateAnakOwnerPermission(id,
                                  aksesKeuangan: v);
                              setDState(() {});
                            },
                          ),
                          SwitchListTile(
                            title: const Text('Lihat Resep',
                                style: TextStyle(fontSize: 12)),
                            value: resep,
                            onChanged: (v) async {
                              await _store.updateAnakOwnerPermission(id,
                                  lihatResep: v);
                              setDState(() {});
                            },
                          ),
                          const Divider(),
                        ],
                      );
                    }).toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddExpenseDialog() {
    final katCtrl = TextEditingController(text: 'Operasional');
    final ketCtrl = TextEditingController();
    final nomCtrl = TextEditingController();
    final now = DateTime.now();
    final tgl =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Pengeluaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: katCtrl,
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),
            TextField(
              controller: ketCtrl,
              decoration: const InputDecoration(labelText: 'Keterangan'),
            ),
            TextField(
              controller: nomCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              final nom = double.tryParse(nomCtrl.text.trim()) ?? 0;
              if (nom <= 0) return;
              final res = await _store.addExpense(
                tanggal: tgl,
                kategori: katCtrl.text.trim(),
                keterangan: ketCtrl.text.trim(),
                nominal: nom,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(res['message'] ?? 'Pengeluaran dicatat'),
                  backgroundColor:
                      res['success'] == true ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showResolveComplaintDialog(Map<String, dynamic> complaint) {
    final replyController = TextEditingController(
      text: 'Mohon maaf atas kendalanya, tim kami segera menindaklanjuti.',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tindak Lanjuti Komplain',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${complaint['customerName']} (${complaint['orderId']})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              '"${complaint['message']}"',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: replyController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Tanggapan / Solusi Owner',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              final res = await _store.updateComplaint(
                complaint['id'].toString(),
                statusKomplain: 'Selesai',
                tanggapan: replyController.text.trim(),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      res['message'] ?? 'Komplain ditandai selesai ditangani.'),
                  backgroundColor:
                      res['success'] == true ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Selesaikan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _showPaymentProofDialog(Map<String, dynamic> order) async {
    final proofPath = (order['paymentProof'] ?? '').toString().trim();
    final proofUrl = DummyDataStore.resolvePaymentProofUrl(proofPath);
    final isUnpaid = order['paymentStatus'] == 'BELUM_LUNAS';

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                            'Bukti Pembayaran • ${order['id']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '${order['customerName']} • ${order['paymentMethod'] ?? 'QRIS'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textBrown,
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
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _store.formatRupiah(order['totalPrice'] as int),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isUnpaid
                              ? AppColors.softAmber
                              : AppColors.softGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isUnpaid ? 'Menunggu Konfirmasi' : 'Lunas',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isUnpaid ? Colors.orange : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    height: 320,
                    color: Colors.white,
                    child: proofUrl.isEmpty
                        ? const Center(
                            child: Text(
                              'Gambar bukti pembayaran tidak tersedia.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : InteractiveViewer(
                            minScale: 0.8,
                            maxScale: 4.0,
                            child: Image.network(
                              proofUrl,
                              fit: BoxFit.contain,
                              headers: const {
                                'ngrok-skip-browser-warning': 'true',
                              },
                              loadingBuilder: (c, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              },
                              errorBuilder: (_, _, _) => const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.broken_image_outlined,
                                          size: 40, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text(
                                        'Gagal memuat gambar bukti pembayaran.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Tutup'),
                      ),
                    ),
                    if (isUnpaid) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          onPressed: () async {
                            final res = await _store
                                .confirmOrderPaid(order['id'] as String);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res['message'] ??
                                    'Pembayaran dikonfirmasi lunas'),
                                backgroundColor: res['success'] == true
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline,
                              color: Colors.white, size: 16),
                          label: const Text(
                            'Konfirmasi Lunas',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showOwnerNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: _store,
        builder: (ctx, _) {
          final proofOrders = [
            ..._store.pendingPaymentProofOrders,
            ..._store.paymentProofOrders
                .where((o) => o['paymentStatus'] != 'BELUM_LUNAS'),
          ];
          final openComplaints =
              _store.complaints.where((c) => c['status'] != 'Selesai').toList();

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.82,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifikasi Owner',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Bukti pembayaran customer & komplain masuk',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textBrown),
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
                  Expanded(
                    child: ListView(
                      children: [
                        const Text(
                          'Bukti Pembayaran Customer',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (proofOrders.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'Belum ada bukti pembayaran yang diunggah customer.',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          )
                        else
                          ...proofOrders.map((order) {
                            final isUnpaid =
                                order['paymentStatus'] == 'BELUM_LUNAS';
                            final proofUrl =
                                DummyDataStore.resolvePaymentProofUrl(
                                    (order['paymentProof'] ?? '').toString());
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isUnpaid
                                      ? Colors.orange.shade200
                                      : AppColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: proofUrl.isEmpty
                                            ? Container(
                                                width: 48,
                                                height: 48,
                                                color: AppColors.creamSurface,
                                                child: const Icon(
                                                    Icons.receipt_long,
                                                    color: AppColors.primary),
                                              )
                                            : Image.network(
                                                proofUrl,
                                                width: 48,
                                                height: 48,
                                                fit: BoxFit.cover,
                                                headers: const {
                                                  'ngrok-skip-browser-warning':
                                                      'true',
                                                },
                                                errorBuilder: (_, _, _) =>
                                                    Container(
                                                  width: 48,
                                                  height: 48,
                                                  color: AppColors.creamSurface,
                                                  child: const Icon(
                                                      Icons.image_outlined,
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
                                              '${order['id']} • ${order['customerName']}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              '${_store.formatRupiah(order['totalPrice'] as int)} • ${order['paymentMethod'] ?? 'QRIS'}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textBrown,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isUnpaid
                                              ? AppColors.softAmber
                                              : AppColors.softGreen,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          isUnpaid ? 'Baru' : 'Lunas',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isUnpaid
                                                ? Colors.orange
                                                : Colors.green,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _showPaymentProofDialog(order),
                                        icon: const Icon(Icons.image_outlined,
                                            size: 15),
                                        label: const Text('Lihat Bukti Bayar',
                                            style: TextStyle(fontSize: 11)),
                                      ),
                                      if (isUnpaid) ...[
                                        const SizedBox(width: 8),
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green),
                                          onPressed: () async {
                                            final res =
                                                await _store.confirmOrderPaid(
                                                    order['id'] as String);
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(res['message'] ??
                                                    'Pembayaran lunas'),
                                                backgroundColor:
                                                    res['success'] == true
                                                        ? Colors.green
                                                        : Colors.red,
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.check,
                                              color: Colors.white, size: 15),
                                          label: const Text('Lunas',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11)),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        const SizedBox(height: 16),
                        const Text(
                          'Komplain Pelanggan Aktif',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (openComplaints.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Text(
                              'Tidak ada komplain aktif.',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          )
                        else
                          ...openComplaints.map(
                            (c) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(
                                  '${c['category']} • ${c['orderId']}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                                subtitle: Text(
                                  '${c['customerName']}: ${c['message']}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                trailing: TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _selectTab(1);
                                  },
                                  child: const Text('Buka'),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleResetWeeklyOpname() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Riwayat Opname Mingguan?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          'Riwayat penyesuaian stock opname minggu ini akan direset dari tampilan laporan mingguan (data stok tetap tersimpan). Lanjutkan?',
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
            child: const Text('Reset Mingguan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _isResettingOpname = true);
    final res = await _store.resetWeeklyOpnameHistory();
    if (!mounted) return;
    setState(() => _isResettingOpname = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? 'Riwayat opname mingguan direset'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      _buildOrdersAndComplaintsTab(),
      _buildStockAndRecipeTab(),
      _buildReportTab(),
    ];
    final subtitles = [
      'Dashboard & Ringkasan Owner',
      'Pesanan & Komplain Pelanggan',
      'Stok Bahan Baku & Resep',
      'Laporan Keuangan & Operasional',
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
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  tooltip: 'Notifikasi Owner',
                  icon: const Icon(Icons.notifications_none,
                      color: AppColors.textDark),
                  onPressed: _showOwnerNotificationsSheet,
                ),
                if (_store.ownerNotificationCount > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _store.ownerNotificationCount > 9
                            ? '9+'
                            : '${_store.ownerNotificationCount}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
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
            const SizedBox(width: 4),
          ],
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long), label: 'Pesanan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.kitchen), label: 'Stok & Resep'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart), label: 'Laporan'),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // TAB 0: DASHBOARD RINGKASAN OWNER
  // ==========================================================
  Widget _buildHomeTab() {
    final lowStocks = _store.lowStockIngredients;
    final totalRevenue =
        (_store.financeSummary['total_pemasukan'] as num?)?.toDouble() ?? 0.0;
    final estimatedProfit =
        (_store.financeSummary['estimasi_keuntungan'] as num?)?.toDouble() ??
            0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kartu Profil Owner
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
                    child: Text('IM',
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
                          const Text('Ibu Melati',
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
                            child: const Text('Owner',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text('Halo Owner! Akses penuh aktif.',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textBrown)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Banner Peringatan Bahan Baku Kritis (Dinamis)
          if (lowStocks.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softRed,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Peringatan Bahan Baku',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              fontSize: 12),
                        ),
                        Text(
                          '${lowStocks.length} Bahan Baku Menipis (${lowStocks.map((e) => e['shortName']).join(', ')})! Segera Restock.',
                          style:
                              const TextStyle(fontSize: 10, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PembelianBahanScreen()),
                      );
                    },
                    child: const Text('Restock',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Banner Bukti Pembayaran Customer Baru
          if (_store.pendingPaymentProofOrders.isNotEmpty) ...[
            InkWell(
              onTap: _showOwnerNotificationsSheet,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${_store.pendingPaymentProofOrders.length} bukti pembayaran customer masuk & menunggu verifikasi.',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.green),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Banner Komplain Pelanggan Baru (Revisi Poin 3)
          if (_store.openComplaintsCount > 0) ...[
            InkWell(
              onTap: () => _selectTab(1),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softAmber,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.report_problem_outlined,
                        color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ada ${_store.openComplaintsCount} komplain pelanggan perlu ditindaklanjuti.',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          const Text(
            'Menu Utama Owner',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMenuCard(
                Icons.menu_book_outlined,
                'Kelola Resep\n& Takaran',
                '${_store.recipes.length} Resep Aktif',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const KelolaResepScreen()),
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildMenuCard(
                Icons.add_shopping_cart_outlined,
                'Pembelian\nBahan Baku',
                '${_store.stockHistory.where((h) => h['jenis_mutasi'] == 'Masuk').length} Transaksi',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PembelianBahanScreen()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMenuCard(
                Icons.fact_check_outlined,
                'Stock Opname\nGudang',
                '${_store.ingredients.length} Item Bahan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StockOpnameScreen(
                        actorLabel: 'Ibu Melati (Owner)',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildMenuCard(
                Icons.receipt_long_outlined,
                'Pengelolaan\nPesanan',
                '${_store.orders.length} Total Order',
                onTap: () => _selectTab(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMenuCard(
                Icons.cake_outlined,
                'Kelola\nProduk Kue',
                '${_store.products.length} Produk',
                onTap: _showManageProductsDialog,
              ),
              const SizedBox(width: 12),
              _buildMenuCard(
                Icons.admin_panel_settings_outlined,
                'Izin Akses\nAnak Owner',
                '${_store.anakOwnerList.length} Akun',
                onTap: _showAnakOwnerPermissionsDialog,
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text(
            'Ringkasan Pendapatan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.creamSurface, AppColors.warmPeach],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.accent),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ringkasan Keuangan (CI4)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('Real-time DB',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Omzet',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          _store.formatRupiah(totalRevenue),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Order',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          '${_store.orders.length} Order',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimasi Laba Bersih',
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                      Text(
                        _store.formatRupiah(estimatedProfit),
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pesanan Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(
                onPressed: () => _selectTab(1),
                child: const Text('Kelola Semua',
                    style: TextStyle(fontSize: 12, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _store.orders.take(3).length,
            itemBuilder: (context, index) =>
                _buildOrderCard(_store.orders[index]),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 1: KONFIRMASI PESANAN SELESAI & KOMPLAIN PELANGGAN
  // ==========================================================
  Widget _buildOrdersAndComplaintsTab() {
    return RefreshIndicator(
      onRefresh: _store.refreshRealtimeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Pesanan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const Text(
              'Jika kue sudah selesai dibuat, klik konfirmasi. Status & kode antrian otomatis muncul di Customer dan Anak Owner.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            if (_store.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Belum ada pesanan masuk.',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _store.orders.length,
                itemBuilder: (context, index) {
                  final order = _store.orders[index];
                  final status = order['status'] as String;
                  final kodeAntrian =
                      (order['kodeAntrian'] ?? '').toString().trim();
                  final isNotReadyYet = status == 'Pesanan Diterima' ||
                      status == 'Menunggu Produksi' ||
                      status == 'Dalam Produksi';
                  final isReadyForDriver =
                      status == 'Pesanan Siap' || status == 'Kurir Dipesan';
                  final isShipping = status == 'Dalam Pengiriman';
                  final isDone = status == 'Selesai';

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
                              child: Text(
                                '${order['id']} • ${order['customerName']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                order['source'] as String,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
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
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _store.formatRupiah(order['totalPrice'] as int),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textBrown,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: isDone || isReadyForDriver
                                    ? AppColors.softGreen
                                    : isShipping
                                        ? Colors.blue.withValues(alpha: 0.12)
                                        : AppColors.softAmber,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDone || isReadyForDriver
                                      ? Colors.green
                                      : isShipping
                                          ? Colors.blue
                                          : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if ((order['paymentProof'] ?? '')
                                .toString()
                                .trim()
                                .isNotEmpty ||
                            order['paymentStatus'] == 'BELUM_LUNAS') ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (order['paymentStatus'] == 'BELUM_LUNAS')
                                const Text(
                                  'Pembayaran: Belum Lunas',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.orange,
                                      fontWeight: FontWeight.w600),
                                )
                              else
                                const Text(
                                  'Pembayaran: Lunas',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600),
                                ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if ((order['paymentProof'] ?? '')
                                      .toString()
                                      .trim()
                                      .isNotEmpty)
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () =>
                                          _showPaymentProofDialog(order),
                                      icon: const Icon(Icons.image_outlined,
                                          size: 14),
                                      label: const Text('Lihat Bukti',
                                          style: TextStyle(fontSize: 11)),
                                    ),
                                  if (order['paymentStatus'] == 'BELUM_LUNAS')
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () async {
                                        final res = await _store
                                            .confirmOrderPaid(
                                                order['id'] as String);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text(res['message'] ?? 'Lunas'),
                                            backgroundColor:
                                                res['success'] == true
                                                    ? Colors.green
                                                    : Colors.red,
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.payments_outlined,
                                          size: 14),
                                      label: const Text('Tandai Lunas',
                                          style: TextStyle(fontSize: 11)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                        if (order['isReceivedConfirmed'] == true)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                Icon(Icons.verified,
                                    color: Colors.green, size: 15),
                                SizedBox(width: 4),
                                Text(
                                  'Dikonfirmasi diterima oleh Customer',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 18),
                        if (isNotReadyYet)
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () => _handleOrderReadyByOwner(order),
                              icon: const Icon(Icons.check_circle_outline,
                                  color: Colors.white, size: 18),
                              label: const Text(
                                'Konfirmasi Pesanan Selesai Dibuat',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12),
                              ),
                            ),
                          )
                        else if (isReadyForDriver)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.softGreen,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Pesanan Selesai Dibuat',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.green),
                                    ),
                                    if (kodeAntrian.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Antrian: $kodeAntrian',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Menunggu driver datang & konfirmasi kode antrian di halaman Anak Owner.',
                                  style: TextStyle(
                                      fontSize: 11, color: AppColors.textBrown),
                                ),
                              ],
                            ),
                          )
                        else if (isShipping)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Sudah diambil driver${kodeAntrian.isNotEmpty ? ' ($kodeAntrian)' : ''}${order['namaKurir'] != null && order['namaKurir'].toString().isNotEmpty ? ' • Kurir: ${order['namaKurir']}' : ''}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue),
                            ),
                          )
                        else if (isDone)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.softGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Pesanan selesai${kodeAntrian.isNotEmpty ? ' ($kodeAntrian)' : ''}.',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
          const SizedBox(height: 20),
          const Text(
            'Komplain & Laporan Masalah Pelanggan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          if (_store.complaints.isEmpty)
            const Text('Belum ada komplain pelanggan.',
                style: TextStyle(fontSize: 12, color: Colors.grey))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _store.complaints.length,
              itemBuilder: (context, index) {
                final c = _store.complaints[index];
                final isResolved = c['status'] == 'Selesai';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isResolved
                          ? Colors.green.shade100
                          : Colors.orange.shade200,
                    ),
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
                                fontSize: 13,
                                color: AppColors.primary),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: isResolved
                                  ? AppColors.softGreen
                                  : AppColors.softAmber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              c['status'] as String,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color:
                                    isResolved ? Colors.green : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${c['customerName']} — ${c['productName']}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c['message'] as String,
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        c['createdAt'] as String,
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      if ((c['reply'] as String).isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Tanggapan: ${c['reply']}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                      if (!isResolved) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: () => _showResolveComplaintDialog(c),
                            child: const Text('Tindak Lanjuti',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11)),
                          ),
                        ),
                      ],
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

  // ==========================================================
  // TAB 2: STOK BAHAN BAKU & AKSES RESEP / OPNAME (POIN 4 & 5)
  // ==========================================================
  Widget _buildStockAndRecipeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const KelolaResepScreen()),
                  );
                },
                icon: const Icon(Icons.menu_book, color: Colors.white, size: 16),
                label: const Text('Kelola Resep',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PembelianBahanScreen()),
                  );
                },
                icon: const Icon(Icons.add_shopping_cart,
                    color: Colors.white, size: 16),
                label: const Text('Pembelian Bahan',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StockOpnameScreen(
                        actorLabel: 'Ibu Melati (Owner)',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.fact_check_outlined, size: 16),
                label:
                    const Text('Stock Opname', style: TextStyle(fontSize: 12)),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SisaProduksiScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Penyesuaian Stok',
                    style: TextStyle(fontSize: 12)),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final namaCtrl = TextEditingController();
                  final stokCtrl = TextEditingController(text: '0');
                  final satCtrl = TextEditingController(text: 'kg');
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Tambah Bahan Baku Baru'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: namaCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Nama Bahan'),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: stokCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration:
                                const InputDecoration(labelText: 'Stok Awal'),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: satCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Satuan (kg/g/ml/butir)'),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, false),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (namaCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(dCtx).showSnackBar(
                                const SnackBar(
                                  content: Text('Nama bahan wajib diisi.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            Navigator.pop(dCtx, true);
                          },
                          child: const Text('Simpan'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true && namaCtrl.text.trim().isNotEmpty) {
                    final parsedStok = double.tryParse(
                            stokCtrl.text.trim().replaceAll(',', '.')) ??
                        0.0;
                    final res = await _store.addIngredient(
                      namaBahan: namaCtrl.text.trim(),
                      jumlahStok: parsedStok < 0 ? 0.0 : parsedStok,
                      satuan: satCtrl.text.trim().isEmpty
                          ? 'kg'
                          : satCtrl.text.trim(),
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(res['message'] ?? 'Bahan ditambahkan'),
                        backgroundColor:
                            res['success'] == true ? Colors.green : Colors.red,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.add, size: 16),
                label:
                    const Text('Tambah Bahan', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Stok Bahan Baku Gudang (Live)',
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
                  border: isLow
                      ? Border.all(color: Colors.red.shade200)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ing['name'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            'Batas minimal: ${_store.formatQuantity(minStock, unit)}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isLow ? AppColors.softRed : AppColors.softGreen,
                        borderRadius: BorderRadius.circular(14),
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
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 3: LAPORAN OPERASIONAL & INVENTORY
  // ==========================================================
  Widget _buildReportTab() {
    final pemasukan =
        (_store.financeSummary['total_pemasukan'] as num?)?.toDouble() ?? 0.0;
    final pengeluaran =
        (_store.financeSummary['total_pengeluaran'] as num?)?.toDouble() ?? 0.0;
    final keuntungan =
        (_store.financeSummary['estimasi_keuntungan'] as num?)?.toDouble() ??
            0.0;
    final weeklyOpnames = _store.weeklyOpnameHistory;
    final stockMutations = _store.nonOpnameReportStockHistory;
    final activeFilter = _store.reportFilterType;
    final periodLabel = activeFilter == 'TODAY'
        ? 'Hari Ini (${_todayIso()})'
        : activeFilter == 'MONTH'
            ? 'Bulan Ini (${_currentMonthIso()})'
            : 'Semua Waktu';

    return RefreshIndicator(
      onRefresh: () => _applyReportFilter(activeFilter),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Laporan Keuangan & Operasional',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  onPressed: _showAddExpenseDialog,
                  icon: const Icon(Icons.add, color: Colors.white, size: 16),
                  label: const Text('Pengeluaran',
                      style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    'Semua',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: activeFilter == 'ALL'
                          ? Colors.white
                          : AppColors.textDark,
                    ),
                  ),
                  selected: activeFilter == 'ALL',
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (_) => _applyReportFilter('ALL'),
                ),
                ChoiceChip(
                  label: Text(
                    'Hari Ini',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: activeFilter == 'TODAY'
                          ? Colors.white
                          : AppColors.textDark,
                    ),
                  ),
                  selected: activeFilter == 'TODAY',
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (_) => _applyReportFilter('TODAY'),
                ),
                ChoiceChip(
                  label: Text(
                    'Bulan Ini',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: activeFilter == 'MONTH'
                          ? Colors.white
                          : AppColors.textDark,
                    ),
                  ),
                  selected: activeFilter == 'MONTH',
                  selectedColor: AppColors.primary,
                  checkmarkColor: Colors.white,
                  backgroundColor: Colors.white,
                  onSelected: (_) => _applyReportFilter('MONTH'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Periode aktif: $periodLabel',
              style: const TextStyle(fontSize: 11, color: AppColors.textBrown),
            ),
            if (_isLoadingReport) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(minHeight: 3),
            ],
            const SizedBox(height: 12),
            _buildReportStatCard(
              'Total Pemasukan (Lunas)',
              _store.formatRupiah(pemasukan),
              Icons.payments_outlined,
              AppColors.softGreen,
              Colors.green,
            ),
            _buildReportStatCard(
              'Total Pengeluaran Operasional',
              _store.formatRupiah(pengeluaran),
              Icons.money_off_outlined,
              AppColors.softRed,
              Colors.red,
            ),
            _buildReportStatCard(
              'Estimasi Keuntungan',
              _store.formatRupiah(keuntungan),
              Icons.trending_up,
              AppColors.softAmber,
              Colors.orange,
            ),
            const SizedBox(height: 16),
            const Text(
              'Riwayat Pengeluaran Terbaru',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            if (_store.expenses.isEmpty)
              const Text('Belum ada catatan pengeluaran pada periode ini.',
                  style: TextStyle(fontSize: 12, color: Colors.grey))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _store.expenses.length,
                itemBuilder: (context, index) {
                  final e = _store.expenses[index];
                  final nom = double.tryParse(e['nominal'].toString()) ?? 0.0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e['kategori']?.toString() ?? '-',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                              Text(
                                  '${e['keterangan'] ?? '-'} • ${e['tanggal_pengeluaran'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text(
                          '-${_store.formatRupiah(nom)}',
                          style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riwayat Penyesuaian Stock Opname',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'Direset otomatis per minggu (Senin 00:00 WIB)',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed:
                      _isResettingOpname ? null : _handleResetWeeklyOpname,
                  icon: const Icon(Icons.restart_alt, size: 16),
                  label: Text(
                    _isResettingOpname ? 'Mereset...' : 'Reset Mingguan',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (weeklyOpnames.isEmpty)
              const Text(
                'Belum ada riwayat penyesuaian stock opname minggu ini.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: weeklyOpnames.length,
                itemBuilder: (context, index) {
                  final op = weeklyOpnames[index];
                  final sys =
                      double.tryParse(op['stok_sebelum'].toString()) ?? 0.0;
                  final phy = double.tryParse(
                          (op['stok_nyata'] ?? op['stok_sesudah']).toString()) ??
                      0.0;
                  final diff = double.tryParse(
                          (op['selisih'] ?? (phy - sys)).toString()) ??
                      0.0;
                  final unit = (op['satuan'] ?? 'kg').toString();
                  final isSurplus = diff >= 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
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
                                    fontWeight: FontWeight.bold, fontSize: 12),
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
              ),
            const SizedBox(height: 16),
            const Text(
              'Riwayat Mutasi Stok Terbaru',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            if (stockMutations.isEmpty)
              const Text(
                'Belum ada mutasi stok pada periode ini.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stockMutations.length,
                itemBuilder: (context, index) {
                  final w = stockMutations[index];
                  final qty =
                      double.tryParse(w['jumlah_perubahan'].toString()) ?? 0.0;
                  final isMasuk = w['jenis_mutasi'] == 'Masuk';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w['nama_bahan']?.toString() ?? '-',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                              Text(
                                  '${w['keterangan'] ?? '-'} • ${w['waktu_mutasi'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Text(
                          '${isMasuk ? '+' : '-'}${_store.formatQuantity(qty, (w['satuan'] ?? 'kg').toString())}',
                          style: TextStyle(
                              color: isMasuk ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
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

  Widget _buildReportStatCard(
    String title,
    String subtitle,
    IconData icon,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.warmCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  color: AppColors.creamSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textBrown)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status'] as String;
    final kodeAntrian = (order['kodeAntrian'] ?? '').toString().trim();
    final isDone = status == 'Selesai' || status == 'Pesanan Siap';
    return InkWell(
      onTap: () => _selectTab(1),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order['customerName'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    '${order['qty']}x ${order['productName']}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _store.formatRupiah(order['totalPrice'] as int),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDone
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDone ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (kodeAntrian.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    kodeAntrian,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
