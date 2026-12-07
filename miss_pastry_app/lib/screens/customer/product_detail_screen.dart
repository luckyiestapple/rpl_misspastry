import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';

/// Halaman detail produk kue (sesuai prototipe halaman 4).
class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  final TextEditingController _notesController = TextEditingController();
  int _qty = 1;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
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

  Future<void> _addToCart() async {
    setState(() => _isSubmitting = true);
    final res = await _store.addToCart(
      widget.product,
      jumlah: _qty,
      catatanItem: _notesController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${_qty}x ${widget.product['name']} ditambahkan ke keranjang.'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal menambahkan ke keranjang'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final id = (p['id'] ?? '').toString();
    final name = (p['name'] ?? '-').toString();
    final category = (p['category'] ?? 'Kue').toString().toUpperCase();
    final price = (p['price'] as int?) ?? 0;
    final desc = (p['desc'] ?? '').toString().trim().isNotEmpty
        ? p['desc'].toString()
        : 'Dibuat segar di dapur Miss Pastry, dikemas rapi dalam wadah dan cocok untuk acara keluarga, arisan, atau hantaran.';
    final assetPath = _assetForProduct(p);
    final fotoUrl = (p['fotoUrl'] ?? '').toString();

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final isFav = _store.isFavorite(id);
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 290,
                            child: Image.asset(
                              assetPath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => fotoUrl.isNotEmpty
                                  ? Image.network(
                                      fotoUrl,
                                      fit: BoxFit.cover,
                                      headers: const {
                                        'ngrok-skip-browser-warning': 'true'
                                      },
                                      errorBuilder: (_, _, _) => Container(
                                        color: (p['color'] as Color?) ??
                                            AppColors.accent,
                                        child: const Icon(Icons.cake,
                                            size: 64, color: Colors.white),
                                      ),
                                    )
                                  : Container(
                                      color: (p['color'] as Color?) ??
                                          AppColors.accent,
                                      child: const Icon(Icons.cake,
                                          size: 64, color: Colors.white),
                                    ),
                            ),
                          ),
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.08),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(Icons.arrow_back,
                                          size: 20, color: AppColors.textDark),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _store.toggleFavorite(id),
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.08),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 20,
                                        color: isFav
                                            ? Colors.red
                                            : AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _store.formatRupiah(price),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              desc,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.textBrown,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Jumlah',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          if (_qty > 1) {
                                            setState(() => _qty--);
                                          }
                                        },
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.accent
                                                .withValues(alpha: 0.45),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.remove,
                                              size: 18,
                                              color: AppColors.primary),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: Text(
                                          '$_qty',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(() => _qty++),
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.add,
                                              size: 18, color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _notesController,
                              decoration: const InputDecoration(
                                hintText: 'Tambah catatan untuk pesanan...',
                                prefixIcon: Icon(Icons.chat_bubble_outline,
                                    size: 18, color: AppColors.textBrown),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _addToCart,
                    icon: const Icon(Icons.shopping_bag_outlined,
                        color: Colors.white),
                    label: Text(
                      _isSubmitting
                          ? 'Menambahkan...'
                          : 'Tambah ke Keranjang • ${_store.formatRupiah(price * _qty)}',
                    ),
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
