import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';

/// State Management aplikasi Miss Pastry yang terhubung ke API CodeIgniter 4.
class DummyDataStore extends ChangeNotifier {
  DummyDataStore._internal();
  static final DummyDataStore instance = DummyDataStore._internal();

  static const List<Map<String, String>> officialCakeChoices = [
    {
      'name': 'Eclair',
      'desc': 'Kue sus lembut dengan topping cokelat bergaris.',
      'image': 'assets/images/eclair.jpeg',
    },
    {
      'name': 'Risoles',
      'desc': 'Risoles gurih renyah berisi ragout / isian lezat.',
      'image': 'assets/images/risoles.jpeg',
    },
    {
      'name': 'Minirollcake Mocca',
      'desc': 'Roll cake mini rasa mocca bergaris krim putih.',
      'image': 'assets/images/minirollcakemocca.jpeg',
    },
    {
      'name': 'Minitart Mocca',
      'desc': 'Tart mini lembut dengan krim mocca klasik.',
      'image': 'assets/images/minitart.jpeg',
    },
    {
      'name': 'Pie Buah',
      'desc': 'Pie renyah berisi vla dan buah stroberi, kiwi, serta anggur.',
      'image': 'assets/images/piebuah.jpeg',
    },
    {
      'name': 'Pie Nenas',
      'desc': 'Pie renyah dengan isian selai nanas manis dan kismis.',
      'image': 'assets/images/pienanas.jpeg',
    },
    {
      'name': 'Lapis Kanji',
      'desc': 'Kue lapis pandan hijau-putih kenyal dengan daun pandan.',
      'image': 'assets/images/lapiskanji.jpeg',
    },
    {
      'name': 'Chic Samosa',
      'desc': 'Samosa renyah berbentuk segitiga kuning isi ayam gurih.',
      'image': 'assets/images/chicsamosa.jpeg',
    },
    {
      'name': 'Lemper',
      'desc': 'Ketan pulen isi ayam suwir berbalut daun pandan.',
      'image': 'assets/images/lemper.jpeg',
    },
    {
      'name': 'Pudding Oreo',
      'desc': 'Puding susu lembut bertabur remahan Oreo dan cokelat.',
      'image': 'assets/images/puddingoreo.jpeg',
    },
  ];

  static Map<String, dynamic> packageConfigForProduct(
      Map<String, dynamic> product) {
    final name = (product['name'] ?? '').toString().toLowerCase();
    final cat = (product['category'] ?? '').toString().toLowerCase();

    if (cat == 'nampan' || name.contains('nampan')) {
      final isBesar = name.contains('besar') || name.contains('56');
      return {
        'isCustomizable': true,
        'packageType': isBesar ? 'Nampan Besar' : 'Nampan Sedang',
        'minKinds': 1,
        'maxKinds': 4,
        'totalPieces': isBesar ? 56 : 36,
        'isExactKinds': false,
      };
    }

    if (cat == 'snackbox' || name.contains('snackbox') || name.contains('snack box')) {
      int exactCount = 4;
      if (name.contains('2')) {
        exactCount = 2;
      } else if (name.contains('3')) {
        exactCount = 3;
      }
      return {
        'isCustomizable': true,
        'packageType': 'Snackbox Isi $exactCount',
        'minKinds': exactCount,
        'maxKinds': exactCount,
        'totalPieces': exactCount,
        'isExactKinds': true,
      };
    }

    return {
      'isCustomizable': false,
      'packageType': 'Satuan',
      'minKinds': 0,
      'maxKinds': 0,
      'totalPieces': 1,
      'isExactKinds': false,
    };
  }

  static String resolveProductAsset(Map<String, dynamic> product) {
    final fotoUrl = (product['fotoUrl'] ?? '').toString().trim();
    if (fotoUrl.startsWith('assets/')) {
      return fotoUrl;
    }
    final name = (product['name'] ?? '').toString().toLowerCase();
    final cat = (product['category'] ?? '').toString().toLowerCase();

    if (name.contains('eclair')) {
      return 'assets/images/eclair.jpeg';
    }
    if (name.contains('risol')) {
      return 'assets/images/risoles.jpeg';
    }
    if (name.contains('miniroll') || name.contains('rollcake') || name.contains('roll cake')) {
      return 'assets/images/minirollcakemocca.jpeg';
    }
    if (name.contains('minitart') || name.contains('mini tart')) {
      return 'assets/images/minitart.jpeg';
    }
    if (name.contains('pie buah')) {
      return 'assets/images/piebuah.jpeg';
    }
    if (name.contains('pie nenas') || name.contains('pie nanas')) {
      return 'assets/images/pienanas.jpeg';
    }
    if (name.contains('lapis')) {
      return 'assets/images/lapiskanji.jpeg';
    }
    if (name.contains('samosa')) {
      return 'assets/images/chicsamosa.jpeg';
    }
    if (name.contains('lemper')) {
      return 'assets/images/lemper.jpeg';
    }
    if (name.contains('pudding') || name.contains('oreo')) {
      return 'assets/images/puddingoreo.jpeg';
    }
    if (name.contains('nampan') && name.contains('besar')) {
      return 'assets/images/nampan_besar.jpg';
    }
    if (name.contains('nampan') || cat == 'nampan') {
      return 'assets/images/nampan_sedang.jpg';
    }
    if (name.contains('snackbox') || cat == 'snackbox') {
      if (name.contains('2')) return 'assets/images/snackbox_2_3.jpg';
      if (name.contains('3')) return 'assets/images/snackbox_samosa.jpg';
      return 'assets/images/snackbox_4.jpg';
    }
    return 'assets/images/nampan_sedang.jpg';
  }

  static String resolvePaymentProofUrl(String proofPath) {
    final clean = proofPath.trim();
    if (clean.isEmpty) return '';
    if (clean.startsWith('http://') ||
        clean.startsWith('https://') ||
        clean.startsWith('data:image/')) {
      return clean;
    }
    final fileName = clean.split('/').last;
    return '${ApiService.baseUrl}/pesanan/bukti-pembayaran/$fileName';
  }

  static String resolveProductNetworkUrl(Map<String, dynamic> product) {
    final assetPath = resolveProductAsset(product);
    final fileName = assetPath.split('/').last;
    return '${ApiService.baseUrl}/produk/gambar/$fileName';
  }

  static String resolveCakeNetworkUrl(String assetPath) {
    final fileName = assetPath.split('/').last;
    return '${ApiService.baseUrl}/produk/gambar/$fileName';
  }

  static const List<String> orderStatuses = [
    'Pesanan Diterima',
    'Menunggu Produksi',
    'Dalam Produksi',
    'Pesanan Siap',
    'Kurir Dipesan',
    'Dalam Pengiriman',
    'Selesai',
  ];

  static String mapBackendStatusToUi(String? backendStatus) {
    switch ((backendStatus ?? '').toUpperCase()) {
      case 'MENUNGGU_PRODUKSI':
        return 'Menunggu Produksi';
      case 'DALAM_PRODUKSI':
        return 'Dalam Produksi';
      case 'PESANAN_SIAP':
        return 'Pesanan Siap';
      case 'KURIR_DIPESAN':
        return 'Kurir Dipesan';
      case 'DALAM_PENGIRIMAN':
        return 'Dalam Pengiriman';
      case 'SELESAI':
        return 'Selesai';
      case 'PESANAN_DITERIMA':
      default:
        return 'Pesanan Diterima';
    }
  }

  static String mapUiStatusToBackend(String uiStatus) {
    switch (uiStatus) {
      case 'Menunggu Produksi':
        return 'MENUNGGU_PRODUKSI';
      case 'Dalam Produksi':
        return 'DALAM_PRODUKSI';
      case 'Pesanan Siap':
        return 'PESANAN_SIAP';
      case 'Kurir Dipesan':
        return 'KURIR_DIPESAN';
      case 'Dalam Pengiriman':
        return 'DALAM_PENGIRIMAN';
      case 'Selesai':
        return 'SELESAI';
      case 'Pesanan Diterima':
      default:
        return 'PESANAN_DITERIMA';
    }
  }

  final List<Map<String, dynamic>> cart = [];
  final Set<String> favoriteProductIds = {};

  bool isFavorite(String productId) => favoriteProductIds.contains(productId);

  void toggleFavorite(String productId) {
    if (favoriteProductIds.contains(productId)) {
      favoriteProductIds.remove(productId);
    } else {
      favoriteProductIds.add(productId);
    }
    notifyListeners();
  }
  final List<Map<String, dynamic>> products = [];
  final List<Map<String, dynamic>> ingredients = [];
  final List<Map<String, dynamic>> recipes = [];
  final List<Map<String, dynamic>> orders = [];
  final List<Map<String, dynamic>> productions = [];
  final List<Map<String, dynamic>> complaints = [];
  final List<Map<String, dynamic>> stockHistory = [];
  final List<Map<String, dynamic>> reportStockHistory = [];
  final List<Map<String, dynamic>> expenses = [];
  final List<Map<String, dynamic>> anakOwnerList = [];
  Timer? _autoRefreshTimer;
  bool _isRefreshing = false;
  String reportFilterType = 'ALL'; // 'ALL', 'TODAY', 'MONTH'
  String? _reportTanggal;
  String? _reportBulan;

  Map<String, dynamic> financeSummary = {
    'total_pemasukan': 0.0,
    'total_pengeluaran': 0.0,
    'estimasi_keuntungan': 0.0,
  };

  int get cartTotal => cart.fold<int>(
        0,
        (sum, item) => sum + ((item['price'] as int) * (item['qty'] as int)),
      );

  int get cartTotalQty =>
      cart.fold<int>(0, (sum, item) => sum + (item['qty'] as int));

  bool get canViewFinance {
    final user = ApiService.currentUser;
    if (user == null) return false;
    final role = (user['role'] ?? '').toString().toUpperCase();
    if (role == 'OWNER') return true;
    return role == 'ANAK_OWNER' && user['izin_akses_keuangan'] == true;
  }

  bool get canViewRecipes {
    final user = ApiService.currentUser;
    if (user == null) return false;
    final role = (user['role'] ?? '').toString().toUpperCase();
    if (role == 'OWNER') return true;
    return role == 'ANAK_OWNER' && user['izin_lihat_resep'] == true;
  }

  bool get canManageWaste {
    final user = ApiService.currentUser;
    if (user == null) return false;
    final role = (user['role'] ?? '').toString().toUpperCase();
    if (role == 'OWNER') return true;
    return role == 'ANAK_OWNER' &&
        (user['izin_kelola_stok'] == true || user['izin_kelola_stok'] == 1);
  }

  void startAutoRefresh({Duration interval = const Duration(seconds: 5)}) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      refreshRealtimeData();
    });
  }

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  Future<void> refreshRealtimeData() async {
    if (_isRefreshing || ApiService.currentUser == null) return;
    _isRefreshing = true;
    try {
      await fetchOrders();
      await fetchComplaints();
      final role = (ApiService.currentUser?['role'] ?? '').toString().toUpperCase();
      if (role == 'OWNER' || role == 'ANAK_OWNER') {
        await fetchProductions();
      }
      notifyListeners();
    } catch (_) {
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> syncFromBackend() async {
    try {
      final role = (ApiService.currentUser?['role'] ?? '').toString().toUpperCase();

      await fetchProducts();

      if (role == 'CUSTOMER') {
        await fetchCart();
      }

      if (role == 'OWNER' || role == 'ANAK_OWNER') {
        await fetchIngredients();
        await fetchStockHistory();
        await fetchProductions();
        if (canViewRecipes) {
          await fetchRecipes();
        }
        if (canViewFinance) {
          await fetchFinanceReport();
        }
      }

      if (role == 'OWNER') {
        await fetchAnakOwnerList();
      }

      await fetchOrders();
      await fetchComplaints();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchProducts() async {
    final resProduk = await ApiService.get('/produk');
    if (resProduk is Map &&
        resProduk['status'] == true &&
        resProduk['data'] is List) {
      final list = resProduk['data'] as List;
      final palette = [
        const Color(0xFFF8BBD0),
        const Color(0xFFFFE0B2),
        const Color(0xFFC8E6C9),
        const Color(0xFFD7CCC8),
        const Color(0xFFFFF3E0),
      ];
      products
        ..clear()
        ..addAll(list
            .where((item) {
              final m = item as Map<String, dynamic>;
              final cat = (m['kategori'] ?? '').toString().toLowerCase();
              final name = (m['nama_kue'] ?? '').toString().toLowerCase();
              return cat != 'cake tray' && !name.contains('cake tray');
            })
            .toList()
            .asMap()
            .entries
            .map((entry) {
          final idx = entry.key;
          final item = entry.value as Map<String, dynamic>;
          return {
            'id': item['id_produk'].toString(),
            'name': item['nama_kue'] ?? '-',
            'category': item['kategori'] ?? 'Kue',
            'price': double.tryParse(item['harga'].toString())?.toInt() ?? 0,
            'desc': item['deskripsi'] ?? '',
            'status': item['status_ketersediaan'] ?? 'TERSEDIA',
            'fotoUrl': item['foto_url'] ?? '',
            'color': palette[idx % palette.length],
          };
        }));
    }
  }

  Future<void> fetchIngredients() async {
    final resBahan = await ApiService.get('/stok-bahan');
    if (resBahan is Map &&
        resBahan['status'] == true &&
        resBahan['data'] is List) {
      final list = resBahan['data'] as List;
      ingredients
        ..clear()
        ..addAll(list.map((item) {
          final m = item as Map<String, dynamic>;
          return {
            'id': m['id_bahan'].toString(),
            'name': m['nama_bahan'] ?? '-',
            'shortName': m['nama_bahan'] ?? '-',
            'stock': double.tryParse(m['jumlah_stok'].toString()) ?? 0.0,
            'unit': m['satuan'] ?? 'kg',
            'minStock': 2.0,
          };
        }));
    }
  }

  Future<void> fetchStockHistory() async {
    final res = await ApiService.get('/stok-bahan/riwayat');
    if (res is Map && res['status'] == true && res['data'] is List) {
      stockHistory
        ..clear()
        ..addAll((res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
      if (_reportTanggal == null && _reportBulan == null) {
        reportStockHistory
          ..clear()
          ..addAll(stockHistory);
      }
    }
  }

  Future<void> fetchRecipes() async {
    final resResep = await ApiService.get('/resep');
    if (resResep is Map &&
        resResep['status'] == true &&
        resResep['data'] is List) {
      final list = resResep['data'] as List;
      final List<Map<String, dynamic>> loaded = [];
      for (final item in list) {
        final m = item as Map<String, dynamic>;
        final idResep = m['id_resep']?.toString() ?? '';
        List<dynamic> rawBahan = [];
        if (m['bahan'] is List) {
          rawBahan = m['bahan'] as List;
        } else if (idResep.isNotEmpty) {
          try {
            final resDetail = await ApiService.get('/resep/$idResep');
            if (resDetail is Map &&
                resDetail['status'] == true &&
                resDetail['data'] is Map &&
                resDetail['data']['bahan'] is List) {
              rawBahan = resDetail['data']['bahan'] as List;
            }
          } catch (_) {}
        }

        final detailIngs = rawBahan.map((b) {
          final bm = b as Map<String, dynamic>;
          return {
            'ingredientId': bm['id_bahan'].toString(),
            'name': bm['nama_bahan'] ?? '-',
            'qty': double.tryParse(bm['takaran'].toString()) ?? 0.0,
            'unit': bm['satuan_takaran'] ?? bm['satuan_stok'] ?? 'g',
            'stockQty': double.tryParse(bm['jumlah_stok']?.toString() ?? '0') ?? 0.0,
            'stockUnit': bm['satuan_stok']?.toString() ?? '',
          };
        }).toList();

        final hasilJadi = double.tryParse(m['hasil_jadi']?.toString() ?? '1') ?? 1.0;
        final satuanHasil = m['satuan_hasil']?.toString() ?? 'Pcs';
        final hasilLabel =
            '${hasilJadi == hasilJadi.roundToDouble() ? hasilJadi.toInt() : hasilJadi} $satuanHasil';
        loaded.add({
          'id': idResep,
          'id_produk': m['id_produk'],
          'recipeName': m['nama_resep'] ?? '-',
          'productName': m['nama_kue'] ?? m['nama_resep'] ?? '-',
          'hasilJadi': hasilJadi,
          'satuanHasil': satuanHasil,
          'yieldInfo': m['langkah_pembuatan']?.toString().isNotEmpty == true
              ? m['langkah_pembuatan'].toString()
              : hasilLabel,
          'hasilLabel': hasilLabel,
          'ingredients': detailIngs,
        });
      }
      recipes
        ..clear()
        ..addAll(loaded);
    }
  }

  Future<void> fetchOrders() async {
    final resPesanan = await ApiService.get('/pesanan');
    if (resPesanan is Map &&
        resPesanan['status'] == true &&
        resPesanan['data'] is List) {
      final list = resPesanan['data'] as List;
      orders
        ..clear()
        ..addAll(list.map((item) {
          final m = item as Map<String, dynamic>;
          final backendStatus = m['status_pesanan']?.toString();
          final rawItems = (m['items'] as List?) ?? [];
          final totalQty = rawItems.fold<int>(
              0, (sum, it) => sum + (int.tryParse(it['jumlah'].toString()) ?? 0));
          final productLabel = rawItems.isNotEmpty
              ? rawItems
                  .map((it) => '${it['nama_kue'] ?? 'Produk'} (${it['jumlah']}x)')
                  .join(', ')
              : 'Pesanan #${m['id_pesanan']}';

          return {
            'id': 'ORD-${m['id_pesanan']}',
            'rawId': m['id_pesanan'],
            'kodeAntrian': m['kode_antrian']?.toString() ?? '',
            'customerName': m['nama_customer'] ?? 'Customer',
            'phone': m['no_telepon'] ?? '-',
            'productName': productLabel,
            'qty': totalQty > 0 ? totalQty : 1,
            'items': rawItems,
            'totalPrice':
                double.tryParse(m['total_transaksi'].toString())?.toInt() ?? 0,
            'status': mapBackendStatusToUi(backendStatus),
            'backendStatus': backendStatus ?? 'PESANAN_DITERIMA',
            'paymentStatus': m['status_pembayaran'] ?? 'BELUM_LUNAS',
            'paymentMethod': m['metode_pembayaran'] ?? 'QRIS',
            'paymentProof': m['bukti_pembayaran'] ?? '',
            'paymentDate': m['tanggal_pembayaran'] ?? '',
            'deliveryMethod': (m['nama_driver'] ?? m['nama_kurir']) != null
                ? 'Kurir'
                : 'Ambil / Kurir',
            'namaKurir': m['nama_kurir'],
            'namaDriver': m['nama_driver'] ?? m['nama_kurir'],
            'waktuSerahTerima': m['waktu_serah_terima'] ?? '',
            'tanggalDiterima': m['tanggal_diterima'],
            'scheduleTime': m['tanggal_kebutuhan'] ?? '-',
            'source': m['sumber_pesanan'] ?? 'Aplikasi',
            'isReceivedConfirmed': backendStatus == 'SELESAI',
            'notes': m['catatan_pesanan'] ?? '',
            'updatedAt': m['tanggal_pemesanan'] ?? '',
          };
        }));
    }
  }

  Future<void> fetchProductions({bool onlyActive = true}) async {
    final endpoint = onlyActive ? '/produksi?aktif=1' : '/produksi';
    final res = await ApiService.get(endpoint);
    if (res is Map && res['status'] == true && res['data'] is List) {
      productions
        ..clear()
        ..addAll((res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
    }
  }

  Future<void> fetchComplaints() async {
    final res = await ApiService.get('/komplain');
    if (res is Map && res['status'] == true && res['data'] is List) {
      complaints
        ..clear()
        ..addAll((res['data'] as List).map((e) {
          final m = e as Map<String, dynamic>;
          return {
            'id': m['id_komplain'].toString(),
            'orderId': 'ORD-${m['id_pesanan']}',
            'rawOrderId': m['id_pesanan'],
            'customerName': m['nama_customer'] ?? 'Customer',
            'category': m['alasan_komplain'] ?? 'Lainnya',
            'message': m['deskripsi_komplain'] ?? '',
            'status': m['status_komplain'] ?? 'Menunggu',
            'reply': m['tanggapan_admin'] ?? '',
            'createdAt': m['tanggal_komplain'] ?? '',
          };
        }));
    }
  }

  Future<Map<String, dynamic>> fetchFinanceReport({
    String? tanggal,
    String? bulan,
  }) async {
    _reportTanggal = (tanggal != null && tanggal.isNotEmpty) ? tanggal : null;
    _reportBulan = (_reportTanggal == null && bulan != null && bulan.isNotEmpty)
        ? bulan
        : null;
    if (_reportTanggal != null) {
      reportFilterType = 'TODAY';
    } else if (_reportBulan != null) {
      reportFilterType = 'MONTH';
    } else {
      reportFilterType = 'ALL';
    }

    var query = '';
    if (_reportTanggal != null) {
      query = '?tanggal=$_reportTanggal';
    } else if (_reportBulan != null) {
      query = '?bulan=$_reportBulan';
    }

    try {
      final res = await ApiService.get('/pengeluaran$query');
      final resRiwayat = await ApiService.get('/stok-bahan/riwayat$query');

      if (resRiwayat is Map &&
          resRiwayat['status'] == true &&
          resRiwayat['data'] is List) {
        reportStockHistory
          ..clear()
          ..addAll((resRiwayat['data'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map)));
      }

      if (res is Map && res['status'] == true && res['data'] is Map) {
        final data = res['data'] as Map;
        if (data['ringkasan'] is Map) {
          final r = data['ringkasan'] as Map;
          financeSummary = {
            'total_pemasukan':
                double.tryParse(r['total_pemasukan'].toString()) ?? 0.0,
            'total_pengeluaran':
                double.tryParse(r['total_pengeluaran'].toString()) ?? 0.0,
            'estimasi_keuntungan':
                double.tryParse(r['estimasi_keuntungan'].toString()) ?? 0.0,
          };
        }
        if (data['items'] is List) {
          expenses
            ..clear()
            ..addAll((data['items'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map)));
        }
        notifyListeners();
        return {'success': true};
      }
      notifyListeners();
      return {
        'success': false,
        'message': (res is Map ? res['message']?.toString() : null) ??
            'Gagal memuat laporan keuangan',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error memuat laporan: $e'};
    }
  }

  Future<Map<String, dynamic>> refreshActiveFinanceReport() {
    return fetchFinanceReport(tanggal: _reportTanggal, bulan: _reportBulan);
  }

  Future<void> fetchAnakOwnerList() async {
    final res = await ApiService.get('/pengguna/anak-owner');
    if (res is Map && res['status'] == true && res['data'] is List) {
      anakOwnerList
        ..clear()
        ..addAll((res['data'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map)));
    }
  }

  Future<void> fetchCart() async {
    final res = await ApiService.get('/keranjang');
    if (res is Map && res['status'] == true && res['data'] is Map) {
      final items = (res['data']['items'] as List?) ?? [];
      final palette = [
        const Color(0xFFF8BBD0),
        const Color(0xFFFFE0B2),
        const Color(0xFFC8E6C9),
        const Color(0xFFD7CCC8),
        const Color(0xFFFFF3E0),
      ];
      cart
        ..clear()
        ..addAll(items.asMap().entries.map((entry) {
          final idx = entry.key;
          final m = entry.value as Map<String, dynamic>;
          final idProduk = m['id_produk'].toString();
          final matched = products.cast<Map<String, dynamic>?>().firstWhere(
                (p) => p?['id'] == idProduk,
                orElse: () => null,
              );
          return {
            'id_detail_keranjang': m['id_detail_keranjang'],
            'id': idProduk,
            'name': m['nama_kue'] ?? '-',
            'category': m['kategori'] ?? '',
            'price': double.tryParse(m['harga'].toString())?.toInt() ?? 0,
            'qty': int.tryParse(m['jumlah'].toString()) ?? 1,
            'subtotal': double.tryParse(m['subtotal'].toString())?.toInt() ?? 0,
            'notes': m['catatan_item']?.toString() ?? '',
            'fotoUrl': m['foto_url']?.toString() ?? '',
            'color': matched?['color'] ?? palette[idx % palette.length],
          };
        }));
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addToCart(
    Map<String, dynamic> product, {
    int jumlah = 1,
    String catatanItem = '',
  }) async {
    try {
      final idProduk = int.tryParse(product['id'].toString());
      if (idProduk == null) {
        return {'success': false, 'message': 'ID produk tidak valid.'};
      }
      final res = await ApiService.post('/keranjang', {
        'id_produk': idProduk,
        'jumlah': jumlah,
        if (catatanItem.trim().isNotEmpty) 'catatan_item': catatanItem.trim(),
      });
      if (res is Map && res['status'] == true) {
        await fetchCart();
        return {
          'success': true,
          'message': res['message'] ?? 'Produk ditambahkan ke keranjang'
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ??
            'Gagal menambahkan ke keranjang'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateCartQty(
      dynamic idDetailKeranjang, int jumlah) async {
    if (jumlah <= 0) {
      return removeCartItem(idDetailKeranjang);
    }
    try {
      final res = await ApiService.put('/keranjang/$idDetailKeranjang', {
        'jumlah': jumlah,
      });
      if (res is Map && res['status'] == true) {
        await fetchCart();
        return {'success': true, 'message': res['message'] ?? 'Diperbarui'};
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal mengubah jumlah'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> removeCartItem(dynamic idDetailKeranjang) async {
    try {
      final res = await ApiService.delete('/keranjang/$idDetailKeranjang');
      if (res is Map && res['status'] == true) {
        await fetchCart();
        return {'success': true, 'message': res['message'] ?? 'Item dihapus'};
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal menghapus item'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> checkoutCart({
    required String tanggalKebutuhan,
    String catatanPesanan = '',
    String metodePembayaran = 'QRIS',
  }) async {
    try {
      final res = await ApiService.post('/pesanan/checkout', {
        'tanggal_kebutuhan': tanggalKebutuhan,
        'catatan_pesanan': catatanPesanan,
        'metode_pembayaran': metodePembayaran,
      });
      if (res is Map && res['status'] == true) {
        cart.clear();
        await fetchOrders();
        notifyListeners();
        return {
          'success': true,
          'data': res['data'],
          'message': res['message'] ?? 'Pesanan berhasil dibuat',
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal checkout'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> addManualOrder({
    required String namaPelanggan,
    required String noTelepon,
    required int idProduk,
    required int jumlah,
    required String tanggalKebutuhan,
    String statusPembayaran = 'LUNAS',
    String metodePembayaran = 'TUNAI',
    String catatan = '',
  }) async {
    try {
      final res = await ApiService.post('/pesanan/manual', {
        'nama_pelanggan': namaPelanggan,
        'no_telepon': noTelepon,
        'tanggal_kebutuhan': tanggalKebutuhan,
        'status_pembayaran': statusPembayaran,
        'metode_pembayaran': metodePembayaran,
        'catatan_pesanan': catatan,
        'items': [
          {'id_produk': idProduk, 'jumlah': jumlah}
        ],
      });
      if (res is Map && res['status'] == true) {
        await fetchOrders();
        if (canViewFinance) await refreshActiveFinanceReport();
        notifyListeners();
        return {'success': true, 'message': res['message'] ?? 'Pesanan dicatat'};
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal mencatat pesanan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> confirmOrderPaid(String orderId) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.put('/pesanan/$rawId/konfirmasi-lunas', {});
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      if (canViewFinance) await refreshActiveFinanceReport();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Pembayaran lunas'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal konfirmasi lunas'
    };
  }

  Future<Map<String, dynamic>> payOrder(
    String orderId, {
    String metodePembayaran = 'QRIS',
    num? nominal,
    String? buktiPembayaran,
  }) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final payload = <String, dynamic>{
      'metode_pembayaran': metodePembayaran,
      'nominal': ?nominal,
      'bukti_pembayaran': ?buktiPembayaran,
    };
    final res = await ApiService.post('/pesanan/$rawId/bayar', payload);
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      if (canViewFinance) await refreshActiveFinanceReport();
      notifyListeners();
      return {
        'success': true,
        'message': res['message'] ?? 'Pembayaran QRIS berhasil dicatat'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Pembayaran gagal'
    };
  }

  Future<Map<String, dynamic>> updateOrderStatus(
      String orderId, String newStatus,
      {String? namaKurir}) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final payload = <String, dynamic>{
      'status_pesanan': mapUiStatusToBackend(newStatus),
      if (namaKurir != null && namaKurir.trim().isNotEmpty)
        'nama_kurir': namaKurir.trim(),
    };
    final res = await ApiService.put('/pesanan/$rawId/status', payload);
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Status diperbarui'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal ubah status'
    };
  }

  Future<Map<String, dynamic>> markOrderReadyByOwner(String orderId) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    try {
      final res = await ApiService.put('/pesanan/$rawId/selesai-dibuat', {});
      if (res is Map && res['status'] == true) {
        await fetchOrders();
        await fetchProductions();
        await fetchIngredients();
        await fetchStockHistory();
        notifyListeners();
        return {
          'success': true,
          'data': res['data'],
          'message': res['message'] ?? 'Pesanan selesai dibuat!',
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ??
            'Gagal mengonfirmasi pesanan selesai dibuat',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  String normalizeQueueCodeInput(String input) {
    final clean = input.trim().toUpperCase();
    if (clean.isEmpty) return '';
    if (RegExp(r'^\d+$').hasMatch(clean)) {
      return 'ANT-${int.parse(clean).toString().padLeft(3, '0')}';
    }
    if (clean.startsWith('ORD-')) {
      final numPart = clean.substring(4);
      if (RegExp(r'^\d+$').hasMatch(numPart)) {
        return 'ANT-${int.parse(numPart).toString().padLeft(3, '0')}';
      }
    }
    return clean;
  }

  Map<String, dynamic>? findOrderByQueueCode(String input) {
    final normalized = normalizeQueueCodeInput(input);
    if (normalized.isEmpty) return null;
    for (final order in orders) {
      final kode = (order['kodeAntrian'] ?? '').toString().toUpperCase();
      if (kode.isNotEmpty && kode == normalized) {
        return order;
      }
      final rawId = order['rawId']?.toString() ?? '';
      if (rawId.isNotEmpty &&
          'ANT-${int.tryParse(rawId)?.toString().padLeft(3, '0')}' == normalized) {
        return order;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> saveDriverInfo({
    required String orderId,
    required String namaDriver,
  }) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    try {
      final res = await ApiService.put('/pesanan/$rawId/info-driver', {
        'nama_driver': namaDriver.trim(),
      });
      if (res is Map && res['status'] == true) {
        await fetchOrders();
        notifyListeners();
        return {
          'success': true,
          'data': res['data'],
          'message':
              res['message'] ?? 'Info driver berhasil disimpan & disinkronkan.',
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ??
            'Gagal menyimpan info driver',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> confirmQueueCodeByDriver({
    String? kodeAntrian,
    String? orderId,
    String? namaKurir,
  }) async {
    final rawId = orderId != null ? _resolveRawOrderId(orderId) : null;
    final cleanKode = (kodeAntrian ?? '').trim();
    final cleanDriver = (namaKurir ?? '').trim();
    try {
      final res = await ApiService.post('/pesanan/konfirmasi-antrian', {
        if (cleanKode.isNotEmpty) 'kode_antrian': cleanKode,
        'id_pesanan': ?rawId,
        if (cleanDriver.isNotEmpty) ...{
          'nama_kurir': cleanDriver,
          'nama_driver': cleanDriver,
        },
      });
      if (res is Map && res['status'] == true) {
        await fetchOrders();
        notifyListeners();
        return {
          'success': true,
          'data': res['data'],
          'message': res['message'] ?? 'Kode antrian berhasil dikonfirmasi!',
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ??
            'Gagal mengonfirmasi kode antrian',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> markCourierOrdered(String orderId) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.post('/pesanan/$rawId/kurir-dipesan', {});
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Kurir dipesan'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal update status kurir'
    };
  }

  Future<Map<String, dynamic>> shipOrder(String orderId,
      {String? namaKurir}) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.put('/pesanan/$rawId/kirim', {
      if (namaKurir != null && namaKurir.trim().isNotEmpty)
        'nama_kurir': namaKurir.trim(),
    });
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Dalam pengiriman'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal kirim pesanan'
    };
  }

  Future<Map<String, dynamic>> confirmOrderReceived(String orderId) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.post('/pesanan/$rawId/konfirmasi-terima', {});
    if (res is Map && res['status'] == true) {
      await fetchOrders();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Pesanan diterima'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal konfirmasi terima'
    };
  }

  Future<Map<String, dynamic>> startProduction(String orderId) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.post('/produksi', {
      'id_pesanan': rawId,
      'status_produksi': 'DALAM_PRODUKSI',
    });
    if (res is Map && res['status'] == true) {
      await fetchProductions();
      await fetchOrders();
      await fetchIngredients();
      await fetchStockHistory();
      notifyListeners();
      return {
        'success': true,
        'data': res['data'],
        'message': res['message'] ?? 'Stok berhasil dipotong otomatis!'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal memulai produksi'
    };
  }

  Future<Map<String, dynamic>> completeProduction(
    int idProduksi, {
    List<Map<String, dynamic>>? pemakaian,
    String? catatan,
  }) async {
    final res = await ApiService.put('/produksi/$idProduksi', {
      'status_produksi': 'SELESAI',
      'pemakaian': ?pemakaian,
      'catatan_kebutuhan_manual': ?catatan,
    });
    if (res is Map && res['status'] == true) {
      await fetchProductions();
      await fetchOrders();
      await fetchIngredients();
      await fetchStockHistory();
      notifyListeners();
      return {
        'success': true,
        'message': 'Produksi selesai! Stok bahan baku berkurang otomatis & pesanan siap.'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal menyelesaikan produksi'
    };
  }

  Future<Map<String, dynamic>?> fetchProductionDetail(int idProduksi) async {
    final res = await ApiService.get('/produksi/$idProduksi');
    if (res is Map && res['status'] == true && res['data'] is Map) {
      return Map<String, dynamic>.from(res['data'] as Map);
    }
    return null;
  }

  Future<Map<String, dynamic>> resetDailyProduction() async {
    final res = await ApiService.post('/produksi/reset-harian', {});
    if (res is Map && res['status'] == true) {
      await fetchProductions();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Reset berhasil'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal reset harian'
    };
  }

  Future<Map<String, dynamic>> addProduct({
    required String namaKue,
    required String kategori,
    required double harga,
    String deskripsi = '',
    String? fotoUrl,
  }) async {
    final res = await ApiService.post('/produk', {
      'nama_kue': namaKue,
      'kategori': kategori,
      'harga': harga,
      'deskripsi': deskripsi,
      if (fotoUrl != null && fotoUrl.isNotEmpty) 'foto_url': fotoUrl,
    });
    if (res is Map && res['status'] == true) {
      await fetchProducts();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Produk tersimpan'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal menambah produk'
    };
  }

  Future<Map<String, dynamic>> updateProduct(
    String id, {
    required String namaKue,
    required String kategori,
    required double harga,
    String deskripsi = '',
    String statusKetersediaan = 'TERSEDIA',
  }) async {
    final res = await ApiService.put('/produk/$id', {
      'nama_kue': namaKue,
      'kategori': kategori,
      'harga': harga,
      'deskripsi': deskripsi,
      'status_ketersediaan': statusKetersediaan,
    });
    if (res is Map && res['status'] == true) {
      await fetchProducts();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Produk diperbarui'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal mengubah produk'
    };
  }

  Future<Map<String, dynamic>> deleteProduct(String id) async {
    final res = await ApiService.delete('/produk/$id');
    if (res is Map && res['status'] == true) {
      await fetchProducts();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Produk dinonaktifkan'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal menonaktifkan produk'
    };
  }

  Future<Map<String, dynamic>> addIngredient({
    required String namaBahan,
    required double jumlahStok,
    required String satuan,
  }) async {
    try {
      final res = await ApiService.post('/stok-bahan', {
        'nama_bahan': namaBahan,
        'jumlah_stok': jumlahStok.toString(),
        'satuan': satuan,
      });
      if (res is Map && res['status'] == true) {
        await fetchIngredients();
        await fetchStockHistory();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ?? 'Bahan ditambahkan'
        };
      }
      String msg =
          (res is Map ? res['message']?.toString() : null) ?? 'Gagal menambah bahan';
      if (res is Map && res['errors'] is Map && (res['errors'] as Map).isNotEmpty) {
        msg = (res['errors'] as Map).values.first.toString();
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server ($e)'};
    }
  }

  Future<Map<String, dynamic>> recordPurchase({
    required String ingredientId,
    required double qty,
    required String inputUnit,
    required int totalCost,
    required String supplier,
    String notes = '',
  }) async {
    final ing = ingredients.firstWhere((i) => i['id'] == ingredientId, orElse: () => {});
    if (ing.isEmpty) {
      return {'success': false, 'message': 'Bahan baku tidak ditemukan'};
    }
    final stockUnit = ing['unit'] as String;
    final addedInStockUnit = convertUnit(qty, inputUnit, stockUnit);

    final res = await ApiService.post('/stok-bahan/pembelian', {
      'id_bahan': int.parse(ingredientId),
      'jumlah': addedInStockUnit,
      'total_biaya': totalCost,
      'supplier': supplier,
      'keterangan': notes,
    });
    if (res is Map && res['status'] == true) {
      await fetchIngredients();
      await fetchStockHistory();
      if (canViewFinance) await refreshActiveFinanceReport();
      notifyListeners();
      return {
        'success': true,
        'message': 'Stok ${ing['name']} bertambah ${formatQuantity(addedInStockUnit, stockUnit)}.'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal mencatat pembelian'
    };
  }

  Future<Map<String, dynamic>> recordStockAdjustment({
    required String ingredientId,
    required double qty,
    required String inputUnit,
    required String tipe, // 'SISA_PRODUKSI' atau 'KELEBIHAN_PEMAKAIAN'
    required String keterangan,
  }) async {
    final ing = ingredients.firstWhere((i) => i['id'] == ingredientId, orElse: () => {});
    if (ing.isEmpty) {
      return {'success': false, 'message': 'Bahan baku tidak ditemukan'};
    }
    final stockUnit = ing['unit'] as String;
    final qtyInStockUnit = convertUnit(qty, inputUnit, stockUnit);

    final res = await ApiService.post('/stok-bahan/penyesuaian', {
      'id_bahan': int.parse(ingredientId),
      'tipe': tipe,
      'jumlah': qtyInStockUnit,
      'keterangan': keterangan,
    });
    if (res is Map && res['status'] == true) {
      await fetchIngredients();
      await fetchStockHistory();
      notifyListeners();
      return {
        'success': true,
        'message': 'Penyesuaian stok ${ing['name']} berhasil disimpan.'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal menyesuaikan stok'
    };
  }

  Future<Map<String, dynamic>> recordFailedProduction({
    int? idProduksi,
    int? idProduk,
    required String namaKue,
    required double jumlahGagal,
    String satuan = 'pcs',
    required String keterangan,
  }) async {
    final res = await ApiService.post('/produksi/gagal', {
      'id_produksi': ?idProduksi,
      'id_produk': ?idProduk,
      'nama_kue': namaKue,
      'jumlah_gagal': jumlahGagal,
      'satuan': satuan,
      'keterangan': keterangan,
    });
    if (res is Map && res['status'] == true) {
      await fetchStockHistory();
      notifyListeners();
      return {
        'success': true,
        'message': res['message'] ?? 'Log kue gagal produksi dicatat.',
      };
    }
    return {
      'success': false,
      'message':
          (res is Map ? res['message'] : null) ?? 'Gagal mencatat kegagalan produksi',
    };
  }

  Future<Map<String, dynamic>> performStockOpname({
    required List<Map<String, dynamic>> items,
  }) async {
    final res = await ApiService.post('/stok-bahan/opname', {'items': items});
    if (res is Map && res['status'] == true) {
      await fetchIngredients();
      await fetchStockHistory();
      if (canViewFinance) await refreshActiveFinanceReport();
      notifyListeners();
      return {
        'success': true,
        'data': res['data'],
        'message': res['message'] ?? 'Stock opname berhasil disimpan'
      };
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal menyimpan stock opname'
    };
  }

  Future<Map<String, dynamic>> resetWeeklyOpnameHistory() async {
    try {
      final res =
          await ApiService.post('/stok-bahan/opname/reset-mingguan', {});
      if (res is Map && res['status'] == true) {
        await fetchStockHistory();
        if (canViewFinance) await refreshActiveFinanceReport();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ??
              'Riwayat stock opname minggu ini berhasil direset',
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ??
            'Gagal mereset riwayat stock opname',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  void saveRecipe({
    String? id,
    required String productName,
    required String yieldInfo,
    double hasilJadi = 1.0,
    String satuanHasil = 'Pcs',
    required List<Map<String, dynamic>> recipeIngredients,
  }) {
    if ((ApiService.currentUser?['role'] ?? '').toString().toUpperCase() !=
        'OWNER') {
      return;
    }
    final matchedProduct = products.cast<Map<String, dynamic>?>().firstWhere(
          (p) =>
              (p?['name'] ?? '').toString().toLowerCase() ==
              productName.toLowerCase(),
          orElse: () => null,
        );
    final idProduk = matchedProduct != null
        ? int.tryParse(matchedProduct['id'].toString())
        : null;
    final bahanPayload = recipeIngredients
        .map((e) {
          final idBahan = int.tryParse(e['ingredientId'].toString());
          if (idBahan == null) return null;
          return {
            'id_bahan': idBahan,
            'takaran': (e['qty'] as num).toDouble(),
            'satuan_takaran': e['unit'].toString(),
          };
        })
        .whereType<Map<String, dynamic>>()
        .toList();

    final payload = <String, dynamic>{
      'id_produk': ?idProduk,
      'nama_resep': productName,
      'hasil_jadi': hasilJadi,
      'satuan_hasil': satuanHasil,
      'langkah_pembuatan': yieldInfo,
      'bahan': bahanPayload,
    };
    final idNum = id != null ? int.tryParse(id) : null;
    if (idNum != null) {
      ApiService.put('/resep/$idNum', payload).then((_) async {
        await fetchRecipes();
        notifyListeners();
      });
    } else {
      ApiService.post('/resep', payload).then((_) async {
        await fetchRecipes();
        notifyListeners();
      });
    }
  }

  void deleteRecipe(String id) {
    final idNum = int.tryParse(id);
    if (idNum != null &&
        (ApiService.currentUser?['role'] ?? '').toString().toUpperCase() ==
            'OWNER') {
      ApiService.delete('/resep/$idNum').then((_) async {
        await fetchRecipes();
        notifyListeners();
      });
    }
  }

  Future<Map<String, dynamic>> submitComplaint({
    required String orderId,
    required String category,
    required String message,
  }) async {
    final rawId = _resolveRawOrderId(orderId);
    if (rawId == null) {
      return {'success': false, 'message': 'ID pesanan tidak valid'};
    }
    final res = await ApiService.post('/komplain', {
      'id_pesanan': rawId,
      'alasan_komplain': category,
      'deskripsi_komplain': message,
    });
    if (res is Map && res['status'] == true) {
      await fetchComplaints();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Komplain terkirim'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal mengirim komplain'
    };
  }

  Future<Map<String, dynamic>> updateComplaint(
    String complaintId, {
    required String statusKomplain,
    required String tanggapan,
  }) async {
    final res = await ApiService.put('/komplain/$complaintId', {
      'status_komplain': statusKomplain,
      'tanggapan_admin': tanggapan,
    });
    if (res is Map && res['status'] == true) {
      await fetchComplaints();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Komplain diperbarui'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal update komplain'
    };
  }

  Future<Map<String, dynamic>> addExpense({
    required String tanggal,
    required String kategori,
    required String keterangan,
    required double nominal,
  }) async {
    final res = await ApiService.post('/pengeluaran', {
      'tanggal_pengeluaran': tanggal,
      'kategori': kategori,
      'keterangan': keterangan,
      'nominal': nominal,
    });
    if (res is Map && res['status'] == true) {
      await refreshActiveFinanceReport();
      return {'success': true, 'message': res['message'] ?? 'Pengeluaran dicatat'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal mencatat pengeluaran'
    };
  }

  Future<Map<String, dynamic>> updateAnakOwnerPermission(
    int idPengguna, {
    bool? aksesKeuangan,
    bool? lihatResep,
  }) async {
    final res = await ApiService.put('/pengguna/$idPengguna/izin', {
      'izin_akses_keuangan': ?aksesKeuangan,
      'izin_lihat_resep': ?lihatResep,
    });
    if (res is Map && res['status'] == true) {
      await fetchAnakOwnerList();
      notifyListeners();
      return {'success': true, 'message': res['message'] ?? 'Izin diperbarui'};
    }
    return {
      'success': false,
      'message': (res is Map ? res['message'] : null) ?? 'Gagal mengubah izin'
    };
  }

  int? _resolveRawOrderId(String orderId) {
    final idx = orders.indexWhere((o) => o['id'] == orderId);
    if (idx != -1 && orders[idx]['rawId'] != null) {
      return int.tryParse(orders[idx]['rawId'].toString());
    }
    return int.tryParse(orderId.replaceFirst('ORD-', ''));
  }

  double convertUnit(double qty, String fromUnit, String toUnit) {
    final from = fromUnit.toLowerCase();
    final to = toUnit.toLowerCase();
    if (from == to) return qty;
    if (from == 'g' && to == 'kg') return qty / 1000.0;
    if (from == 'kg' && to == 'g') return qty * 1000.0;
    if (from == 'ml' && to == 'l') return qty / 1000.0;
    if (from == 'l' && to == 'ml') return qty * 1000.0;
    return qty;
  }

  String formatQuantity(double qty, String unit) {
    final lower = unit.toLowerCase();
    if (lower == 'g' && qty >= 1000) {
      final kg = qty / 1000.0;
      final formatted =
          kg == kg.roundToDouble() ? kg.toInt().toString() : kg.toStringAsFixed(2);
      return '$formatted kg';
    }
    if (lower == 'ml' && qty >= 1000) {
      final liter = qty / 1000.0;
      final formatted = liter == liter.roundToDouble()
          ? liter.toInt().toString()
          : liter.toStringAsFixed(2);
      return '$formatted L';
    }
    final clean =
        qty == qty.roundToDouble() ? qty.toInt().toString() : qty.toStringAsFixed(1);
    return '$clean $unit';
  }

  String formatRupiah(num amount) {
    final str = amount.toInt().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reversedIndex = str.length - i;
      buffer.write(str[i]);
      if (reversedIndex > 1 && reversedIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  List<Map<String, dynamic>> get lowStockIngredients {
    return ingredients
        .where((item) => (item['stock'] as double) <= (item['minStock'] as double))
        .toList();
  }

  int get openComplaintsCount {
    return complaints.where((c) => c['status'] != 'Selesai').length;
  }

  List<Map<String, dynamic>> get paymentProofOrders {
    return orders
        .where((o) => (o['paymentProof'] ?? '').toString().trim().isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> get pendingPaymentProofOrders {
    return orders
        .where((o) =>
            (o['paymentProof'] ?? '').toString().trim().isNotEmpty &&
            o['paymentStatus'] == 'BELUM_LUNAS')
        .toList();
  }

  int get ownerNotificationCount {
    return openComplaintsCount + pendingPaymentProofOrders.length;
  }

  List<Map<String, dynamic>> get activeReportStockHistory {
    if (reportFilterType != 'ALL' || reportStockHistory.isNotEmpty) {
      return reportStockHistory;
    }
    return stockHistory;
  }

  List<Map<String, dynamic>> get nonOpnameReportStockHistory {
    return activeReportStockHistory.where((h) {
      final isPenyesuaian = h['jenis_mutasi'] == 'Penyesuaian';
      final isOpname = h['stok_nyata'] != null || h['selisih'] != null;
      return !(isPenyesuaian && isOpname);
    }).toList();
  }

  List<Map<String, dynamic>> get weeklyOpnameHistory {
    return activeReportStockHistory.where((h) {
      final isPenyesuaian = h['jenis_mutasi'] == 'Penyesuaian';
      final isOpname = h['stok_nyata'] != null || h['selisih'] != null;
      final notReset = h['is_opname_reset']?.toString() != '1';
      return isPenyesuaian && isOpname && notReset;
    }).toList();
  }
}
