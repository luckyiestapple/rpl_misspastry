import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';
import 'product_detail_screen.dart';

/// Halaman katalog semua kue dengan pencarian, filter kategori, & grid 2 kolom (sesuai prototipe halaman 5).
class SemuaKueScreen extends StatefulWidget {
  final String initialCategory;

  const SemuaKueScreen({super.key, this.initialCategory = 'Semua'});

  @override
  State<SemuaKueScreen> createState() => _SemuaKueScreenState();
}

class _SemuaKueScreenState extends State<SemuaKueScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  late String _selectedCategory;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  String _assetForProduct(Map<String, dynamic> p) {
    final name = (p['name'] ?? '').toString().toLowerCase();
    final cat = (p['category'] ?? '').toString().toLowerCase();
    if (name.contains('oreo') || cat.contains('pudding')) {
      return 'assets/images/pudding_oreo.jpg';
    }
    if (name.contains('lapis') || name.contains('pandan')) {
      return 'assets/images/lapis_kanji.jpg';
    }
    if (name.contains('samosa')) {
      return 'assets/images/snackbox_samosa.jpg';
    }
    if (name.contains('nampan') && name.contains('besar')) {
      return 'assets/images/nampan_besar.jpg';
    }
    if (name.contains('nampan')) {
      return 'assets/images/nampan_sedang.jpg';
    }
    if (name.contains('snack')) {
      return 'assets/images/snackbox_2_3.jpg';
    }
    if (name.contains('pie')) {
      return 'assets/images/nampan_pie_nenas.jpg';
    }
    return 'assets/images/cake_tray_1.jpg';
  }

  Future<void> _quickAdd(Map<String, dynamic> product) async {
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final dynamicCats = <String>{'Semua'};
        for (final p in _store.products) {
          final c = (p['category'] ?? '').toString().trim();
          if (c.isNotEmpty) dynamicCats.add(c);
        }
        final categories = dynamicCats.toList();
        if (!categories.contains(_selectedCategory)) {
          _selectedCategory = 'Semua';
        }

        final q = _searchQuery.toLowerCase();
        final filtered = _store.products.where((p) {
          final cat = (p['category'] ?? '').toString();
          final matchesCat = _selectedCategory == 'Semua' ||
              cat.toLowerCase() == _selectedCategory.toLowerCase();
          final matchesSearch = q.isEmpty ||
              (p['name'] ?? '').toString().toLowerCase().contains(q) ||
              (p['desc'] ?? '').toString().toLowerCase().contains(q);
          return matchesCat && matchesSearch;
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(Icons.arrow_back,
                              size: 20, color: AppColors.textDark),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Semua Kue',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Cari kue...',
                      prefixIcon:
                          const Icon(Icons.search, color: AppColors.textBrown),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(
                            color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                isSelected ? AppColors.primary : Colors.white,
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
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textBrown,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'Kue tidak ditemukan.',
                            style: TextStyle(color: AppColors.textBrown),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (context, index) {
                            final p = filtered[index];
                            final id = (p['id'] ?? '').toString();
                            final isFav = _store.isFavorite(id);
                            final assetPath = _assetForProduct(p);
                            final fotoUrl = (p['fotoUrl'] ?? '').toString();

                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: p),
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                    top: Radius.circular(17)),
                                            child: SizedBox.expand(
                                              child: Image.asset(
                                                assetPath,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) =>
                                                    fotoUrl.isNotEmpty
                                                        ? Image.network(
                                                            fotoUrl,
                                                            fit: BoxFit.cover,
                                                            headers: const {
                                                              'ngrok-skip-browser-warning':
                                                                  'true'
                                                            },
                                                            errorBuilder: (_,
                                                                    _, _) =>
                                                                Container(
                                                              color: AppColors
                                                                  .background,
                                                              child: const Icon(
                                                                  Icons.cake,
                                                                  color: AppColors
                                                                      .primary),
                                                            ),
                                                          )
                                                        : Container(
                                                            color: AppColors
                                                                .background,
                                                            child: const Icon(
                                                                Icons.cake,
                                                                color: AppColors
                                                                    .primary),
                                                          ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: GestureDetector(
                                              onTap: () =>
                                                  _store.toggleFavorite(id),
                                              child: Container(
                                                width: 30,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.92),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  isFav
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                                  size: 16,
                                                  color: isFav
                                                      ? Colors.red
                                                      : AppColors.textBrown,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          10, 10, 10, 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (p['name'] ?? '-').toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _store.formatRupiah(
                                                      (p['price'] as int?) ??
                                                          0),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () => _quickAdd(p),
                                                child: Container(
                                                  width: 28,
                                                  height: 28,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: AppColors.primary,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(Icons.add,
                                                      size: 16,
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ],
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
