import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';

/// Halaman detail & pemilihan isi kue untuk paket Cake Tray (Kecil ±15 pcs / Besar ±30 pcs, maks 4 jenis kue).
class CakeTrayOrderScreen extends StatefulWidget {
  const CakeTrayOrderScreen({super.key});

  @override
  State<CakeTrayOrderScreen> createState() => _CakeTrayOrderScreenState();
}

class _CakeTrayOrderScreenState extends State<CakeTrayOrderScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  bool _isBesar = true;
  final List<String> _selectedCakes = [];
  bool _isSubmitting = false;

  Map<String, dynamic>? _findMatchingProduct(bool isBesar) {
    final keyword = isBesar ? 'besar' : 'kecil';
    final pcsKey = isBesar ? '30' : '15';
    for (final p in _store.products) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final cat = (p['category'] ?? '').toString().toLowerCase();
      if ((name.contains('tray') || cat.contains('tray')) &&
          (name.contains(keyword) || name.contains(pcsKey))) {
        return p;
      }
    }
    for (final p in _store.products) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final cat = (p['category'] ?? '').toString().toLowerCase();
      if (name.contains('tray') || cat.contains('tray')) {
        return p;
      }
    }
    return _store.products.isNotEmpty ? _store.products.first : null;
  }

  int _priceForSize(bool isBesar) {
    final matched = _findMatchingProduct(isBesar);
    if (matched != null && (matched['price'] as int? ?? 0) > 0) {
      return matched['price'] as int;
    }
    return isBesar ? 195000 : 110000;
  }

  void _toggleCake(String name) {
    setState(() {
      if (_selectedCakes.contains(name)) {
        _selectedCakes.remove(name);
      } else if (_selectedCakes.length < 4) {
        _selectedCakes.add(name);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maksimal pilih 4 jenis kue untuk Cake Tray.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    });
  }

  Future<void> _submitToCart() async {
    if (_selectedCakes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 jenis kue terlebih dahulu.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final product = _findMatchingProduct(_isBesar);
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk Cake Tray belum tersedia di katalog.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final sizeLabel =
        _isBesar ? 'Cake Tray Besar (±30 pcs)' : 'Cake Tray Kecil (±15 pcs)';
    final res = await _store.addToCart(
      product,
      jumlah: 1,
      catatanItem: '$sizeLabel: ${_selectedCakes.join(', ')}',
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$sizeLabel dengan isi ${_selectedCakes.join(', ')} ditambahkan ke keranjang.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context, _selectedCakes.join(', '));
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
    final kecilPrice = _priceForSize(false);
    final besarPrice = _priceForSize(true);
    final activePrice = _isBesar ? besarPrice : kecilPrice;
    final bannerImage = _isBesar
        ? 'assets/images/cake_tray_1.jpg'
        : 'assets/images/cake_tray_2.jpg';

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
                    'Cake Tray',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        bannerImage,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 180,
                          color: AppColors.accent.withValues(alpha: 0.4),
                          child: const Center(
                            child: Icon(Icons.cake,
                                size: 48, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Pilih ukuran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _TraySizeCard(
                            title: 'Kecil',
                            pcsText: '±15 pcs',
                            priceText: _store.formatRupiah(kecilPrice),
                            isSelected: !_isBesar,
                            onTap: () => setState(() => _isBesar = false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TraySizeCard(
                            title: 'Besar',
                            pcsText: '±30 pcs',
                            priceText: _store.formatRupiah(besarPrice),
                            isSelected: _isBesar,
                            onTap: () => setState(() => _isBesar = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pilih isi kue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${_selectedCakes.length} dari 4 macam',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...DummyDataStore.officialCakeChoices.map((cake) {
                      final name = cake['name']!;
                      final img = cake['image']!;
                      final isChecked = _selectedCakes.contains(name);

                      return GestureDetector(
                        onTap: () => _toggleCake(name),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isChecked
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: isChecked ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  img,
                                  width: 46,
                                  height: 46,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 46,
                                    height: 46,
                                    color: AppColors.background,
                                    child: const Icon(Icons.cake,
                                        color: AppColors.primary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isChecked
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isChecked
                                        ? AppColors.primary
                                        : Colors.grey.shade400,
                                    width: 1.5,
                                  ),
                                ),
                                child: isChecked
                                    ? const Icon(Icons.check,
                                        size: 16, color: Colors.white)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isBesar
                            ? 'Cake Tray Besar · ±30 pcs'
                            : 'Cake Tray Kecil · ±15 pcs',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textBrown,
                        ),
                      ),
                      Text(
                        _store.formatRupiah(activePrice),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitToCart,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text('Tambah ke Keranjang'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraySizeCard extends StatelessWidget {
  final String title;
  final String pcsText;
  final String priceText;
  final bool isSelected;
  final VoidCallback onTap;

  const _TraySizeCard({
    required this.title,
    required this.pcsText,
    required this.priceText,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              pcsText,
              style: const TextStyle(fontSize: 12, color: AppColors.textBrown),
            ),
            const SizedBox(height: 6),
            Text(
              priceText,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
