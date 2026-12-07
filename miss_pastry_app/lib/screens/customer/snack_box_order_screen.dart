import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';

/// Halaman detail & pemilihan isi kue untuk paket Snack Box (2, 3, atau 4 macam).
class SnackBoxOrderScreen extends StatefulWidget {
  const SnackBoxOrderScreen({super.key});

  @override
  State<SnackBoxOrderScreen> createState() => _SnackBoxOrderScreenState();
}

class _SnackBoxOrderScreenState extends State<SnackBoxOrderScreen> {
  final DummyDataStore _store = DummyDataStore.instance;
  int _selectedCount = 3;
  final List<String> _selectedCakes = [];
  bool _isSubmitting = false;

  Map<String, dynamic>? _findMatchingProduct(int count) {
    for (final p in _store.products) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final cat = (p['category'] ?? '').toString().toLowerCase();
      if ((name.contains('snack') || cat.contains('snack')) &&
          name.contains('$count')) {
        return p;
      }
    }
    for (final p in _store.products) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final cat = (p['category'] ?? '').toString().toLowerCase();
      if (name.contains('snack') || cat.contains('snack')) {
        return p;
      }
    }
    return _store.products.isNotEmpty ? _store.products.first : null;
  }

  int _priceForCount(int count) {
    final matched = _findMatchingProduct(count);
    if (matched != null && (matched['price'] as int? ?? 0) > 0) {
      return matched['price'] as int;
    }
    switch (count) {
      case 2:
        return 12000;
      case 4:
        return 22000;
      case 3:
      default:
        return 17000;
    }
  }

  void _selectCount(int count) {
    setState(() {
      _selectedCount = count;
      if (_selectedCakes.length > count) {
        _selectedCakes.removeRange(count, _selectedCakes.length);
      }
    });
  }

  void _toggleCake(String name) {
    setState(() {
      if (_selectedCakes.contains(name)) {
        _selectedCakes.remove(name);
      } else if (_selectedCakes.length < _selectedCount) {
        _selectedCakes.add(name);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Maksimal pilih $_selectedCount macam kue untuk paket ini.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    });
  }

  Future<void> _submitToCart() async {
    if (_selectedCakes.length < _selectedCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Pilih $_selectedCount macam kue dulu (${_selectedCakes.length}/$_selectedCount).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final product = _findMatchingProduct(_selectedCount);
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk Snack Box belum tersedia di katalog.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await _store.addToCart(
      product,
      jumlah: 1,
      catatanItem: 'Snack Box isi $_selectedCount macam: ${_selectedCakes.join(', ')}',
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Snack Box isi $_selectedCount macam (${_selectedCakes.join(', ')}) ditambahkan ke keranjang.',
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
    final activePrice = _priceForCount(_selectedCount);
    final bannerImage = _selectedCount == 4
        ? 'assets/images/snackbox_4.jpg'
        : 'assets/images/snackbox_2_3.jpg';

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
                    'Snack Box',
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
                            child: Icon(Icons.inventory_2,
                                size: 48, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Jumlah isi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [2, 3, 4].map((count) {
                        final isSelected = _selectedCount == count;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: count == 4 ? 0 : 10),
                            child: GestureDetector(
                              onTap: () => _selectCount(count),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: isSelected ? 1.8 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '$count macam',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pilih kue',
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
                            '${_selectedCakes.length} dari $_selectedCount macam',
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
                        'Snack Box · isi $_selectedCount macam',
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
