import 'package:flutter/material.dart';
import 'api_service.dart';
/// State Management lokal berbasis List/Map dummy untuk seluruh aktor
/// (Owner, Anak Owner, dan Customer) sebelum terhubung ke API CodeIgniter 4.
class DummyDataStore extends ChangeNotifier {
  DummyDataStore._internal();
  static final DummyDataStore instance = DummyDataStore._internal();
  static String mapBackendStatusToUi(String? backendStatus) {
    switch ((backendStatus ?? '').toUpperCase()) {
      case 'DIBAYAR':
        return 'Dibayar';
      case 'DALAM_PRODUKSI':
        return 'Dalam Produksi';
      case 'SIAP_DIPRODUKSI':
        return 'Siap Diambil/Dikirim';
      case 'SELESAI':
        return 'Selesai';
      case 'MENUNGGU_KONFIRMASI':
      default:
        return 'Menunggu Konfirmasi';
    }
  }

  static String mapUiStatusToBackend(String uiStatus) {
    switch (uiStatus) {
      case 'Dibayar':
        return 'DIBAYAR';
      case 'Dalam Produksi':
        return 'DALAM_PRODUKSI';
      case 'Siap Diambil/Dikirim':
        return 'SIAP_DIPRODUKSI';
      case 'Selesai':
        return 'SELESAI';
      case 'Menunggu Konfirmasi':
      default:
        return 'MENUNGGU_KONFIRMASI';
    }
  }

  final List<Map<String, dynamic>> cart = [];

  int get cartTotal => cart.fold<int>(
        0,
        (sum, item) => sum + ((item['price'] as int) * (item['qty'] as int)),
      );

  int get cartTotalQty =>
      cart.fold<int>(0, (sum, item) => sum + (item['qty'] as int));

  Future<void> syncFromBackend() async {
    try {
      final role = (ApiService.currentUser?['role'] ?? '').toString().toUpperCase();

      await fetchProducts();

      if (role == 'CUSTOMER') {
        await fetchCart();
      }

      if (role == 'OWNER' || role == 'ANAK_OWNER') {
        await fetchIngredients();
        await fetchRecipes();
      }

      await fetchOrders();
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
        ..addAll(list.asMap().entries.map((entry) {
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
        List<Map<String, dynamic>> detailIngs = [];
        if (idResep.isNotEmpty) {
          try {
            final resDetail = await ApiService.get('/resep/$idResep');
            if (resDetail is Map &&
                resDetail['status'] == true &&
                resDetail['data'] is Map &&
                resDetail['data']['bahan'] is List) {
              detailIngs = (resDetail['data']['bahan'] as List).map((b) {
                final bm = b as Map<String, dynamic>;
                return {
                  'ingredientId': bm['id_bahan'].toString(),
                  'name': bm['nama_bahan'] ?? '-',
                  'qty': double.tryParse(bm['takaran'].toString()) ?? 0.0,
                  'unit': bm['satuan_takaran'] ?? 'g',
                };
              }).toList();
            }
          } catch (_) {}
        }
        loaded.add({
          'id': idResep,
          'id_produk': m['id_produk'],
          'productName': m['nama_kue'] ?? m['nama_resep'] ?? '-',
          'yieldInfo': m['langkah_pembuatan']?.toString().isNotEmpty == true
              ? m['langkah_pembuatan'].toString()
              : '1 Batch',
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
          return {
            'id': 'ORD-${m['id_pesanan']}',
            'rawId': m['id_pesanan'],
            'customerName': m['nama_customer'] ?? 'Customer',
            'phone': m['no_telepon'] ?? '-',
            'productName': 'Pesanan #${m['id_pesanan']}',
            'qty': 1,
            'totalPrice':
                double.tryParse(m['total_transaksi'].toString())?.toInt() ?? 0,
            'status': mapBackendStatusToUi(backendStatus),
            'backendStatus': backendStatus ?? 'MENUNGGU_KONFIRMASI',
            'paymentStatus': m['status_pembayaran'] ?? 'BELUM_LUNAS',
            'paymentMethod': m['metode_pembayaran'] ?? 'TRANSFER',
            'deliveryMethod': 'Ambil / Kirim',
            'scheduleTime': m['tanggal_kebutuhan'] ?? '-',
            'source': 'Online App',
            'isProductionDeducted': backendStatus == 'DALAM_PRODUKSI' ||
                backendStatus == 'SELESAI',
            'isReceivedConfirmed': backendStatus == 'SELESAI',
            'notes': m['catatan_pesanan'] ?? '',
            'updatedAt': m['tanggal_pemesanan'] ?? '',
          };
        }));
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
            'price': double.tryParse(m['harga'].toString())?.toInt() ?? 0,
            'qty': int.tryParse(m['jumlah'].toString()) ?? 1,
            'subtotal': double.tryParse(m['subtotal'].toString())?.toInt() ?? 0,
            'color': matched?['color'] ?? palette[idx % palette.length],
          };
        }));
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addToCart(Map<String, dynamic> product,
      {int jumlah = 1}) async {
    try {
      final idProduk = int.tryParse(product['id'].toString());
      if (idProduk == null) {
        return {'success': false, 'message': 'ID produk tidak valid.'};
      }
      final res = await ApiService.post('/keranjang', {
        'id_produk': idProduk,
        'jumlah': jumlah,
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
    String metodePembayaran = 'TRANSFER',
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

  Future<Map<String, dynamic>?> fetchOrderDetail(dynamic rawId) async {
    try {
      final res = await ApiService.get('/pesanan/$rawId');
      if (res is Map && res['status'] == true && res['data'] is Map) {
        return Map<String, dynamic>.from(res['data'] as Map);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> payOrder(
    String orderId, {
    String metodePembayaran = 'TRANSFER',
    num? nominal,
  }) async {
    try {
      final idx = orders.indexWhere((o) => o['id'] == orderId);
      final rawId = idx != -1
          ? orders[idx]['rawId']
          : int.tryParse(orderId.replaceFirst('ORD-', ''));
      if (rawId == null) {
        return {'success': false, 'message': 'ID pesanan tidak ditemukan'};
      }
      final payload = <String, dynamic>{
        'metode_pembayaran': metodePembayaran,
      };
      if (nominal != null) {
        payload['nominal'] = nominal;
      }
      final res = await ApiService.post('/pesanan/$rawId/bayar', payload);
      if (res is Map && res['status'] == true) {
        await fetchOrders();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ?? 'Pembayaran berhasil dicatat'
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Pembayaran gagal'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> addProduct({
    required String namaKue,
    required String kategori,
    required double harga,
    String deskripsi = '',
    String? fotoUrl,
  }) async {
    try {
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
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateProduct(
    String id, {
    required String namaKue,
    required String kategori,
    required double harga,
    String deskripsi = '',
    String? fotoUrl,
    String statusKetersediaan = 'TERSEDIA',
  }) async {
    try {
      final res = await ApiService.put('/produk/$id', {
        'nama_kue': namaKue,
        'kategori': kategori,
        'harga': harga,
        'deskripsi': deskripsi,
        'status_ketersediaan': statusKetersediaan,
        if (fotoUrl != null && fotoUrl.isNotEmpty) 'foto_url': fotoUrl,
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
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteProduct(String id) async {
    try {
      final res = await ApiService.delete('/produk/$id');
      if (res is Map && res['status'] == true) {
        await fetchProducts();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ?? 'Produk dinonaktifkan'
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal menghapus produk'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> addIngredient({
    required String namaBahan,
    required double jumlahStok,
    required String satuan,
  }) async {
    try {
      final res = await ApiService.post('/stok-bahan', {
        'nama_bahan': namaBahan,
        'jumlah_stok': jumlahStok,
        'satuan': satuan,
      });
      if (res is Map && res['status'] == true) {
        await fetchIngredients();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ?? 'Stok bahan ditambahkan'
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal menambah bahan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateIngredient(
    String id, {
    required String namaBahan,
    required double jumlahStok,
    required String satuan,
  }) async {
    try {
      final res = await ApiService.put('/stok-bahan/$id', {
        'nama_bahan': namaBahan,
        'jumlah_stok': jumlahStok,
        'satuan': satuan,
      });
      if (res is Map && res['status'] == true) {
        await fetchIngredients();
        notifyListeners();
        return {
          'success': true,
          'message': res['message'] ?? 'Stok bahan diperbarui'
        };
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal mengubah bahan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteIngredient(String id) async {
    try {
      final res = await ApiService.delete('/stok-bahan/$id');
      if (res is Map && res['status'] == true) {
        await fetchIngredients();
        notifyListeners();
        return {'success': true, 'message': res['message'] ?? 'Bahan dihapus'};
      }
      return {
        'success': false,
        'message': (res is Map ? res['message'] : null) ?? 'Gagal menghapus bahan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<void> _syncIngredientStockToBackend(Map<String, dynamic> ing) async {
    final idNum = int.tryParse(ing['id'].toString());
    if (idNum == null) return;
    try {
      await ApiService.put('/stok-bahan/$idNum', {
        'nama_bahan': ing['name'],
        'jumlah_stok': ing['stock'],
        'satuan': ing['unit'],
      });
    } catch (_) {}
  }

  // Tahapan status pesanan berurutan sesuai revisi dosen poin 2
  static const List<String> orderStatuses = [
    'Menunggu Konfirmasi',
    'Dibayar',
    'Dalam Produksi',
    'Siap Diambil/Dikirim',
    'Selesai',
  ];

  // ==========================================================
  // 1. DATA PRODUK KATALOG
  // ==========================================================
  // TODO: Integrasi API -> GET /api/products (CodeIgniter 4)
  final List<Map<String, dynamic>> products = [
    {
      'id': 'prd_1',
      'name': 'Strawberry Shortcake 16cm',
      'category': 'Kue Tart',
      'price': 190000,
      'desc': 'Sponge lembut berawan dengan krim vanilla & stroberi segar.',
      'color': const Color(0xFFF8BBD0),
    },
    {
      'id': 'prd_2',
      'name': 'Almond Croissant',
      'category': 'Pastry',
      'price': 28000,
      'desc': 'Kulit renyah berlapis mentega dengan isian frangipane almond.',
      'color': const Color(0xFFFFE0B2),
    },
    {
      'id': 'prd_3',
      'name': 'Matcha Tart',
      'category': 'Kue Tart',
      'price': 165000,
      'desc': 'Tart cokelat putih dan matcha premium asal Uji Jepang.',
      'color': const Color(0xFFC8E6C9),
    },
    {
      'id': 'prd_4',
      'name': 'Lotus Biscoff Cake',
      'category': 'Kue Tart',
      'price': 210000,
      'desc': 'Kue lembut karamel rempah dengan selai & remahan Biscoff.',
      'color': const Color(0xFFD7CCC8),
    },
    {
      'id': 'prd_5',
      'name': 'Brioche Milk Bun',
      'category': 'Roti',
      'price': 24000,
      'desc': 'Roti susu lembut isi custard vanilla tabur gula halus.',
      'color': const Color(0xFFFFF3E0),
    },
  ];

  // ==========================================================
  // 2. DATA STOK BAHAN BAKU (GUDANG)
  // ==========================================================
  // TODO: Integrasi API -> GET /api/ingredients (CodeIgniter 4)
  final List<Map<String, dynamic>> ingredients = [
    {
      'id': 'ing_1',
      'name': 'Tepung Terigu Protein Rendah',
      'shortName': 'Tepung',
      'stock': 8000.0, // disimpan dalam gram (8 kg)
      'unit': 'g',
      'minStock': 3000.0,
    },
    {
      'id': 'ing_2',
      'name': 'Stroberi Segar',
      'shortName': 'Stroberi',
      'stock': 1800.0, // 1.8 kg (di bawah minStock -> peringatan kritis)
      'unit': 'g',
      'minStock': 2000.0,
    },
    {
      'id': 'ing_3',
      'name': 'Gula Halus',
      'shortName': 'Gula Halus',
      'stock': 4500.0,
      'unit': 'g',
      'minStock': 1500.0,
    },
    {
      'id': 'ing_4',
      'name': 'Whipping Cream',
      'shortName': 'Whipping Cream',
      'stock': 1500.0, // 1.5 L (kritis)
      'unit': 'ml',
      'minStock': 2000.0,
    },
    {
      'id': 'ing_5',
      'name': 'Mentega Anchor Unsalted',
      'shortName': 'Mentega',
      'stock': 4000.0,
      'unit': 'g',
      'minStock': 1500.0,
    },
    {
      'id': 'ing_6',
      'name': 'Telur Ayam Segar',
      'shortName': 'Telur',
      'stock': 60.0,
      'unit': 'butir',
      'minStock': 24.0,
    },
    {
      'id': 'ing_7',
      'name': 'Bubuk Matcha Uji',
      'shortName': 'Matcha',
      'stock': 900.0,
      'unit': 'g',
      'minStock': 300.0,
    },
    {
      'id': 'ing_8',
      'name': 'Selai Lotus Biscoff',
      'shortName': 'Lotus Biscoff',
      'stock': 2200.0,
      'unit': 'g',
      'minStock': 800.0,
    },
  ];

  // ==========================================================
  // 3. DATA RESEP KUE (REVISI POIN 4)
  // ==========================================================
  // TODO: Integrasi API -> GET /api/recipes (CodeIgniter 4)
  final List<Map<String, dynamic>> recipes = [
    {
      'id': 'rcp_1',
      'productName': 'Strawberry Shortcake 16cm',
      'yieldInfo': '1 Loyang Cake',
      'ingredients': [
        {
          'ingredientId': 'ing_1',
          'name': 'Tepung Terigu Protein Rendah',
          'qty': 500.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_2',
          'name': 'Stroberi Segar',
          'qty': 200.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_3',
          'name': 'Gula Halus',
          'qty': 150.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_4',
          'name': 'Whipping Cream',
          'qty': 250.0,
          'unit': 'ml',
        },
        {
          'ingredientId': 'ing_6',
          'name': 'Telur Ayam Segar',
          'qty': 4.0,
          'unit': 'butir',
        },
      ],
    },
    {
      'id': 'rcp_2',
      'productName': 'Lotus Biscoff Cake',
      'yieldInfo': '1 Loyang Cake',
      'ingredients': [
        {
          'ingredientId': 'ing_1',
          'name': 'Tepung Terigu Protein Rendah',
          'qty': 450.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_8',
          'name': 'Selai Lotus Biscoff',
          'qty': 250.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_5',
          'name': 'Mentega Anchor Unsalted',
          'qty': 200.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_6',
          'name': 'Telur Ayam Segar',
          'qty': 4.0,
          'unit': 'butir',
        },
      ],
    },
    {
      'id': 'rcp_3',
      'productName': 'Matcha Tart',
      'yieldInfo': '1 Box Tart',
      'ingredients': [
        {
          'ingredientId': 'ing_1',
          'name': 'Tepung Terigu Protein Rendah',
          'qty': 300.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_7',
          'name': 'Bubuk Matcha Uji',
          'qty': 45.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_5',
          'name': 'Mentega Anchor Unsalted',
          'qty': 150.0,
          'unit': 'g',
        },
      ],
    },
    {
      'id': 'rcp_4',
      'productName': 'Almond Croissant',
      'yieldInfo': '1 Pcs Pastry',
      'ingredients': [
        {
          'ingredientId': 'ing_1',
          'name': 'Tepung Terigu Protein Rendah',
          'qty': 120.0,
          'unit': 'g',
        },
        {
          'ingredientId': 'ing_5',
          'name': 'Mentega Anchor Unsalted',
          'qty': 80.0,
          'unit': 'g',
        },
      ],
    },
  ];

  // ==========================================================
  // 4. RIWAYAT PEMBELIAN, WASTE, DAN STOCK OPNAME (REVISI POIN 5)
  // ==========================================================
  // TODO: Integrasi API -> GET /api/purchases (CodeIgniter 4)
  final List<Map<String, dynamic>> purchaseHistory = [
    {
      'id': 'pur_1',
      'ingredientId': 'ing_1',
      'ingredientName': 'Tepung Terigu Protein Rendah',
      'qty': 5000.0,
      'unit': 'g',
      'totalCost': 75000,
      'supplier': 'TBK Cahaya Baking',
      'date': '30 Okt 2026',
      'notes': 'Restock tepung mingguan',
    },
  ];

  // TODO: Integrasi API -> GET /api/waste (CodeIgniter 4)
  final List<Map<String, dynamic>> wasteHistory = [
    {
      'id': 'wst_1',
      'itemName': 'Stroberi Segar',
      'qty': 200.0,
      'unit': 'g',
      'reason': 'Buah memar / tidak layak hias',
      'recordedBy': 'Raka Melati (Anak Owner)',
      'date': '30 Okt 2026, 07:15',
    },
  ];

  // TODO: Integrasi API -> GET /api/stock-opname (CodeIgniter 4)
  final List<Map<String, dynamic>> opnameHistory = [
    {
      'id': 'opn_1',
      'ingredientName': 'Gula Halus',
      'systemStock': 4600.0,
      'physicalStock': 4500.0,
      'diff': -100.0,
      'unit': 'g',
      'notes': 'Susut takaran ayak',
      'checkedBy': 'Ibu Melati (Owner)',
      'date': '29 Okt 2026, 17:00',
    },
  ];

  // ==========================================================
  // 5. DATA PESANAN & TRACKING (REVISI POIN 1, 2, 3)
  // ==========================================================
  // TODO: Integrasi API -> GET /api/orders (CodeIgniter 4)
  final List<Map<String, dynamic>> orders = [
    {
      'id': 'ORD-1041',
      'customerName': 'Fiona Tanuwijaya',
      'phone': '0812-3456-7890',
      'productName': 'Strawberry Shortcake 16cm',
      'qty': 4,
      'totalPrice': 760000,
      'status': 'Dibayar',
      'deliveryMethod': 'Dikirim Kurir',
      'scheduleTime': '08:00 WIB',
      'source': 'Online App',
      'isProductionDeducted': false,
      'isReceivedConfirmed': false,
      'notes': 'Tulisan kartu: Happy Birthday Mama',
      'updatedAt': '30 Okt, 07:30',
    },
    {
      'id': 'ORD-1042',
      'customerName': 'Nadia Aurelia',
      'phone': '0813-9988-1122',
      'productName': 'Lotus Biscoff Cake',
      'qty': 2,
      'totalPrice': 420000,
      'status': 'Menunggu Konfirmasi',
      'deliveryMethod': 'Ambil di Toko',
      'scheduleTime': '10:30 WIB',
      'source': 'Online App',
      'isProductionDeducted': false,
      'isReceivedConfirmed': false,
      'notes': 'Ambil jam 14.00 siang',
      'updatedAt': '30 Okt, 08:05',
    },
    {
      'id': 'ORD-1039',
      'customerName': 'Clara Wijaya',
      'phone': '0811-2233-4455',
      'productName': 'Matcha Tart',
      'qty': 1,
      'totalPrice': 165000,
      'status': 'Siap Diambil/Dikirim',
      'deliveryMethod': 'Ambil di Toko',
      'scheduleTime': '09:00 WIB',
      'source': 'Online App',
      'isProductionDeducted': true,
      'isReceivedConfirmed': false,
      'notes': 'Pakai pita pastel pink',
      'updatedAt': '30 Okt, 09:45',
    },
    {
      'id': 'ORD-1035',
      'customerName': 'Clara Wijaya',
      'phone': '0811-2233-4455',
      'productName': 'Almond Croissant',
      'qty': 3,
      'totalPrice': 84000,
      'status': 'Selesai',
      'deliveryMethod': 'Dikirim Kurir',
      'scheduleTime': 'Kemarin',
      'source': 'Online App',
      'isProductionDeducted': true,
      'isReceivedConfirmed': true,
      'notes': 'Hangatkan sebentar sebelum dikemas',
      'updatedAt': '29 Okt, 16:20',
    },
  ];

  // ==========================================================
  // 6. DATA KOMPLAIN PELANGGAN (REVISI POIN 3)
  // ==========================================================
  // TODO: Integrasi API -> GET /api/complaints (CodeIgniter 4)
  final List<Map<String, dynamic>> complaints = [
    {
      'id': 'CMP-01',
      'orderId': 'ORD-1035',
      'customerName': 'Clara Wijaya',
      'productName': 'Almond Croissant (3x)',
      'category': 'Terlambat',
      'message': 'Kurir tiba 25 menit lebih lambat dari jadwal jam 16.00.',
      'status': 'Menunggu Tindak Lanjut',
      'reply': '',
      'createdAt': '29 Okt 2026, 16:45',
    },
  ];

  // ==========================================================
  // HELPER KONVERSI & FORMAT SATUAN
  // ==========================================================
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

  String _nowLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return 'Hari ini, $hh:$mm';
  }

  // ==========================================================
  // GETTERS RINGKASAN
  // ==========================================================
  List<Map<String, dynamic>> get lowStockIngredients {
    return ingredients
        .where((item) => (item['stock'] as double) <= (item['minStock'] as double))
        .toList();
  }

  int get openComplaintsCount {
    return complaints.where((c) => c['status'] != 'Selesai').length;
  }

  // ==========================================================
  // AKSI REVISI POIN 4: KELOLA RESEP & OTOMATISASI PRODUKSI
  // ==========================================================
  void saveRecipe({
    String? id,
    required String productName,
    required String yieldInfo,
    required List<Map<String, dynamic>> recipeIngredients,
  }) {
    // TODO: Integrasi API -> POST /api/recipes atau PUT /api/recipes/{id}
    if (id != null) {
      final idx = recipes.indexWhere((r) => r['id'] == id);
      if (idx != -1) {
        recipes[idx] = {
          'id': id,
          'productName': productName,
          'yieldInfo': yieldInfo,
          'ingredients': recipeIngredients,
        };
        notifyListeners();
        return;
      }
    }

    // Jika produk sudah punya resep dengan nama sama, perbarui resepnya
    final existingIdx = recipes.indexWhere(
      (r) => (r['productName'] as String).toLowerCase() == productName.toLowerCase(),
    );
    if (existingIdx != -1) {
      recipes[existingIdx]['yieldInfo'] = yieldInfo;
      recipes[existingIdx]['ingredients'] = recipeIngredients;
    } else {
      recipes.insert(0, {
        'id': 'rcp_${DateTime.now().millisecondsSinceEpoch}',
        'productName': productName,
        'yieldInfo': yieldInfo,
        'ingredients': recipeIngredients,
      });
    }
    // Sinkronkan resep ke CI4 (Khusus OWNER)
    if ((ApiService.currentUser?['role'] ?? '').toString().toUpperCase() ==
        'OWNER') {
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
        'langkah_pembuatan': yieldInfo,
        'bahan': bahanPayload,
      };
      final idNum = id != null ? int.tryParse(id) : null;
      if (idNum != null) {
        ApiService.put('/resep/$idNum', payload).then((_) => fetchRecipes());
      } else {
        ApiService.post('/resep', payload).then((_) => fetchRecipes());
      }
    }
    notifyListeners();
  }

  void deleteRecipe(String id) {
    recipes.removeWhere((r) => r['id'] == id);
    final idNum = int.tryParse(id);
    if (idNum != null &&
        (ApiService.currentUser?['role'] ?? '').toString().toUpperCase() ==
            'OWNER') {
      ApiService.delete('/resep/$idNum');
    }
    notifyListeners();
  }

  /// Menjalankan "Mulai Produksi" pada pesanan & memotong stok bahan baku otomatis.
  /// Mengembalikan Map: {'success': bool, 'message': String}
  Map<String, dynamic> startProductionAndDeductStock(String orderId) {
    // TODO: Integrasi API -> POST /api/production/start (CI4 DB Transaction)
    final orderIndex = orders.indexWhere((o) => o['id'] == orderId);
    if (orderIndex == -1) {
      return {'success': false, 'message': 'Pesanan tidak ditemukan.'};
    }

    final order = orders[orderIndex];
    final String productName = order['productName'] as String;
    final int orderQty = order['qty'] as int;

    if (order['isProductionDeducted'] == true) {
      orders[orderIndex]['status'] = 'Dalam Produksi';
      orders[orderIndex]['updatedAt'] = _nowLabel();
      notifyListeners();
      return {
        'success': true,
        'message': 'Status pesanan $orderId diperbarui ke Dalam Produksi.',
      };
    }

    final recipeIndex = recipes.indexWhere(
      (r) => (r['productName'] as String).toLowerCase() == productName.toLowerCase(),
    );

    if (recipeIndex == -1) {
      orders[orderIndex]['status'] = 'Dalam Produksi';
      orders[orderIndex]['updatedAt'] = _nowLabel();
      notifyListeners();
      return {
        'success': true,
        'message':
            'Produksi dimulai untuk $productName ($orderQty pcs). Catatan: Resep belum diatur sehingga stok bahan tidak terpotong.',
      };
    }

    final recipe = recipes[recipeIndex];
    final List<dynamic> reqIngredients = recipe['ingredients'] as List<dynamic>;

    // Cek ketersediaan stok semua bahan terlebih dahulu
    final List<String> shortages = [];
    for (final req in reqIngredients) {
      final ingId = req['ingredientId'] as String;
      final reqQtyPerUnit = (req['qty'] as num).toDouble();
      final reqUnit = req['unit'] as String;
      final ingIndex = ingredients.indexWhere((i) => i['id'] == ingId);
      if (ingIndex == -1) continue;

      final ing = ingredients[ingIndex];
      final stockUnit = ing['unit'] as String;
      final currentStock = (ing['stock'] as num).toDouble();
      final neededInStockUnit =
          convertUnit(reqQtyPerUnit * orderQty, reqUnit, stockUnit);

      if (currentStock < neededInStockUnit) {
        final kurang = neededInStockUnit - currentStock;
        shortages.add(
          '${ing['shortName'] ?? ing['name']} (kurang ${formatQuantity(kurang, stockUnit)})',
        );
      }
    }

    if (shortages.isNotEmpty) {
      return {
        'success': false,
        'message':
            'Stok bahan baku tidak mencukupi: ${shortages.join(', ')}. Silakan catat Pembelian Bahan Baku terlebih dahulu.',
      };
    }

    // Potong stok setiap bahan sesuai takaran resep x jumlah pesanan
    final List<String> deductedSummary = [];
    for (final req in reqIngredients) {
      final ingId = req['ingredientId'] as String;
      final reqQtyPerUnit = (req['qty'] as num).toDouble();
      final reqUnit = req['unit'] as String;
      final ingIndex = ingredients.indexWhere((i) => i['id'] == ingId);
      if (ingIndex == -1) continue;

      final ing = ingredients[ingIndex];
      final stockUnit = ing['unit'] as String;
      final neededInStockUnit =
          convertUnit(reqQtyPerUnit * orderQty, reqUnit, stockUnit);

      ingredients[ingIndex]['stock'] =
          ((ing['stock'] as num).toDouble() - neededInStockUnit)
              .clamp(0.0, double.infinity);
      _syncIngredientStockToBackend(ingredients[ingIndex]);

      final labelName = ing['shortName'] ?? ing['name'];
      deductedSummary.add(
        'Stok $labelName berkurang ${formatQuantity(neededInStockUnit, stockUnit)}',
      );
    }

    orders[orderIndex]['status'] = 'Dalam Produksi';
    orders[orderIndex]['isProductionDeducted'] = true;
    orders[orderIndex]['updatedAt'] = _nowLabel();
    final rawId = orders[orderIndex]['rawId'];
    if (rawId != null) {
      ApiService.put('/pesanan/$rawId/status', {
        'status_pesanan': 'DALAM_PRODUKSI',
      });
    }
    notifyListeners();

    return {
      'success': true,
      'message': deductedSummary.join(' â€¢ '),
    };
  }

  // ==========================================================
  // AKSI REVISI POIN 5: PEMBELIAN, WASTE, DAN STOCK OPNAME
  // ==========================================================
  String recordPurchase({
    required String ingredientId,
    required double qty,
    required String inputUnit,
    required int totalCost,
    required String supplier,
    String notes = '',
  }) {
    // TODO: Integrasi API -> POST /api/purchases (CodeIgniter 4)
    final idx = ingredients.indexWhere((i) => i['id'] == ingredientId);
    if (idx == -1) return 'Bahan baku tidak ditemukan';

    final ing = ingredients[idx];
    final stockUnit = ing['unit'] as String;
    final addedInStockUnit = convertUnit(qty, inputUnit, stockUnit);

    ingredients[idx]['stock'] =
        (ing['stock'] as num).toDouble() + addedInStockUnit;
    _syncIngredientStockToBackend(ingredients[idx]);

    if (totalCost > 0) {
      final now = DateTime.now();
      final tgl =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      ApiService.post('/pengeluaran', {
        'tanggal_pengeluaran': tgl,
        'kategori': 'Pembelian Bahan Baku',
        'keterangan': '${ing['name']} (${formatQuantity(addedInStockUnit, stockUnit)}) - $supplier',
        'nominal': totalCost,
      });
    }

    purchaseHistory.insert(0, {
      'id': 'pur_${DateTime.now().millisecondsSinceEpoch}',
      'ingredientId': ingredientId,
      'ingredientName': ing['name'],
      'qty': addedInStockUnit,
      'unit': stockUnit,
      'totalCost': totalCost,
      'supplier': supplier.isEmpty ? 'Supplier Umum' : supplier,
      'date': _nowLabel(),
      'notes': notes,
    });

    notifyListeners();
    return 'Stok ${ing['name']} bertambah ${formatQuantity(addedInStockUnit, stockUnit)}.';
  }

  String recordWaste({
    required String ingredientId,
    required double qty,
    required String inputUnit,
    required String reason,
    String recordedBy = 'Raka Melati (Anak Owner)',
  }) {
    // TODO: Integrasi API -> POST /api/waste (CodeIgniter 4)
    final idx = ingredients.indexWhere((i) => i['id'] == ingredientId);
    if (idx == -1) return 'Bahan baku tidak ditemukan';

    final ing = ingredients[idx];
    final stockUnit = ing['unit'] as String;
    final reducedInStockUnit = convertUnit(qty, inputUnit, stockUnit);
    final currentStock = (ing['stock'] as num).toDouble();

    ingredients[idx]['stock'] =
        (currentStock - reducedInStockUnit).clamp(0.0, double.infinity);
    _syncIngredientStockToBackend(ingredients[idx]);

    wasteHistory.insert(0, {
      'id': 'wst_${DateTime.now().millisecondsSinceEpoch}',
      'itemName': ing['name'],
      'qty': reducedInStockUnit,
      'unit': stockUnit,
      'reason': reason,
      'recordedBy': recordedBy,
      'date': _nowLabel(),
    });

    notifyListeners();
    return 'Sisa produksi / waste ${ing['name']} (${formatQuantity(reducedInStockUnit, stockUnit)}) dicatat & stok dikurangi.';
  }

  int performStockOpname({
    required Map<String, double> physicalCountsInStockUnit,
    required Map<String, String> notesByIngredientId,
    required String checkedBy,
  }) {
    // TODO: Integrasi API -> POST /api/stock-opname (CodeIgniter 4)
    int adjustedCount = 0;
    for (final entry in physicalCountsInStockUnit.entries) {
      final idx = ingredients.indexWhere((i) => i['id'] == entry.key);
      if (idx == -1) continue;

      final ing = ingredients[idx];
      final systemStock = (ing['stock'] as num).toDouble();
      final physicalStock = entry.value;
      final diff = physicalStock - systemStock;

      if (diff.abs() > 0.001) {
        ingredients[idx]['stock'] = physicalStock;
        _syncIngredientStockToBackend(ingredients[idx]);
        opnameHistory.insert(0, {
          'id': 'opn_${DateTime.now().millisecondsSinceEpoch}_${ing['id']}',
          'ingredientName': ing['name'],
          'systemStock': systemStock,
          'physicalStock': physicalStock,
          'diff': diff,
          'unit': ing['unit'],
          'notes': (notesByIngredientId[entry.key] ?? '').trim().isEmpty
              ? 'Penyesuaian stok fisik gudang'
              : notesByIngredientId[entry.key]!.trim(),
          'checkedBy': checkedBy,
          'date': _nowLabel(),
        });
        adjustedCount++;
      }
    }
    notifyListeners();
    return adjustedCount;
  }

  // ==========================================================
  // AKSI REVISI POIN 1, 2, 3: PESANAN, STATUS, PENERIMAAN & KOMPLAIN
  // ==========================================================
  void addManualOrCustomerOrder({
    required String customerName,
    required String phone,
    required String productName,
    required int qty,
    required int unitPrice,
    required String deliveryMethod,
    required String initialStatus,
    required String source,
    String notes = '',
  }) {
    // TODO: Integrasi API -> POST /api/orders/manual atau POST /api/orders
    final newId = 'ORD-${1043 + orders.length}';
    orders.insert(0, {
      'id': newId,
      'customerName': customerName,
      'phone': phone,
      'productName': productName,
      'qty': qty,
      'totalPrice': unitPrice * qty,
      'status': initialStatus,
      'deliveryMethod': deliveryMethod,
      'scheduleTime': 'Hari Ini',
      'source': source,
      'isProductionDeducted': false,
      'isReceivedConfirmed': false,
      'notes': notes,
      'updatedAt': _nowLabel(),
    });
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final idx = orders.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      orders[idx]['status'] = newStatus;
      orders[idx]['updatedAt'] = _nowLabel();
      final rawId = orders[idx]['rawId'];
      if (rawId != null) {
        ApiService.put('/pesanan/$rawId/status', {
          'status_pesanan': mapUiStatusToBackend(newStatus),
        });
      }
      notifyListeners();
    }
  }

  void confirmOrderReceived(String orderId) {
    final idx = orders.indexWhere((o) => o['id'] == orderId);
    if (idx != -1) {
      orders[idx]['isReceivedConfirmed'] = true;
      orders[idx]['status'] = 'Selesai';
      orders[idx]['updatedAt'] = _nowLabel();
      final rawId = orders[idx]['rawId'];
      if (rawId != null) {
        ApiService.put('/pesanan/$rawId/status', {
          'status_pesanan': 'SELESAI',
        });
      }
      notifyListeners();
    }
  }

  void submitComplaint({
    required String orderId,
    required String customerName,
    required String productName,
    required String category,
    required String message,
  }) {
    // TODO: Integrasi API -> POST /api/complaints (CodeIgniter 4)
    complaints.insert(0, {
      'id': 'CMP-0${complaints.length + 1}',
      'orderId': orderId,
      'customerName': customerName,
      'productName': productName,
      'category': category,
      'message': message,
      'status': 'Menunggu Tindak Lanjut',
      'reply': '',
      'createdAt': _nowLabel(),
    });
    notifyListeners();
  }

  void resolveComplaint(String complaintId, String reply) {
    // TODO: Integrasi API -> PATCH /api/complaints/{id} (CodeIgniter 4)
    final idx = complaints.indexWhere((c) => c['id'] == complaintId);
    if (idx != -1) {
      complaints[idx]['status'] = 'Selesai';
      complaints[idx]['reply'] = reply;
      notifyListeners();
    }
  }
}
