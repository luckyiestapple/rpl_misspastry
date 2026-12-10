import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/dummy_data_store.dart';
import '../../widgets/pastry_ui.dart';

/// Halaman Kelola Resep (Revisi Poin 4 - Owner)
/// Menentukan takaran bahan baku per produk kue agar stok otomatis berkurang saat produksi.
class KelolaResepScreen extends StatefulWidget {
  const KelolaResepScreen({super.key});

  @override
  State<KelolaResepScreen> createState() => _KelolaResepScreenState();
}

class _KelolaResepScreenState extends State<KelolaResepScreen> {
  final DummyDataStore _store = DummyDataStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
    _refreshData();
  }

  Future<void> _refreshData() async {
    await Future.wait([
      _store.fetchProducts(),
      _store.fetchIngredients(),
      _store.fetchRecipes(),
    ]);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _showRecipeFormDialog(
      {Map<String, dynamic>? existingRecipe}) async {
    await Future.wait([
      _store.fetchProducts(),
      _store.fetchIngredients(),
    ]);
    if (!mounted) return;
    if (_store.products.isEmpty || _store.ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data produk atau bahan baku masih kosong.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final bool isEdit = existingRecipe != null;
    final List<String> productChoices = _store.products
        .map((p) => p['name'] as String)
        .toList();

    String selectedProduct = isEdit
        ? existingRecipe['productName'] as String
        : productChoices.first;
    final yieldController = TextEditingController(
      text: isEdit ? existingRecipe['yieldInfo'] as String : '1 Loyang Cake',
    );

    // Salinan daftar bahan resep untuk diedit di modal
    final List<Map<String, dynamic>> draftIngredients = isEdit
        ? (existingRecipe['ingredients'] as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList()
        : [
            {
              'ingredientId': _store.ingredients.first['id'],
              'name': _store.ingredients.first['name'],
              'qty': 500.0,
              'unit': _store.ingredients.first['unit'],
            }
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
                        Text(
                          isEdit ? 'Edit Resep Kue' : 'Tambah Resep Baru',
                          style: const TextStyle(
                            fontSize: 18,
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
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: productChoices.contains(selectedProduct)
                          ? selectedProduct
                          : productChoices.first,
                      decoration: InputDecoration(
                        labelText: 'Nama Produk Kue',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: productChoices
                          .map((name) =>
                              DropdownMenuItem(value: name, child: Text(name)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedProduct = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: yieldController,
                      decoration: InputDecoration(
                        labelText: 'Hasil Per Resep (cth: 1 Loyang Cake)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Takaran Bahan Baku',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            final defaultIng = _store.ingredients.first;
                            setModalState(() {
                              draftIngredients.add({
                                'ingredientId': defaultIng['id'],
                                'name': defaultIng['name'],
                                'qty': 100.0,
                                'unit': defaultIng['unit'],
                              });
                            });
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Tambah Bahan'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: draftIngredients.length,
                      itemBuilder: (_, index) {
                        final item = draftIngredients[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _store.ingredients.any((i) =>
                                              i['id'] == item['ingredientId'])
                                          ? item['ingredientId'] as String
                                          : _store.ingredients.first['id']
                                              as String,
                                      isExpanded: true,
                                      decoration: const InputDecoration(
                                        labelText: 'Bahan Baku',
                                        isDense: true,
                                        border: OutlineInputBorder(),
                                      ),
                                      items: _store.ingredients
                                          .map(
                                            (ing) => DropdownMenuItem<String>(
                                              value: ing['id'] as String,
                                              child: Text(
                                                ing['name'] as String,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val == null) return;
                                        final chosen = _store.ingredients
                                            .firstWhere((i) => i['id'] == val);
                                        setModalState(() {
                                          item['ingredientId'] = val;
                                          item['name'] = chosen['name'];
                                          item['unit'] = chosen['unit'];
                                        });
                                      },
                                    ),
                                  ),
                                  if (draftIngredients.length > 1)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.red),
                                      onPressed: () {
                                        setModalState(() {
                                          draftIngredients.removeAt(index);
                                        });
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      initialValue:
                                          (item['qty'] as num).toString(),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      decoration: const InputDecoration(
                                        labelText: 'Jumlah Takaran',
                                        isDense: true,
                                        border: OutlineInputBorder(),
                                      ),
                                      onChanged: (val) {
                                        item['qty'] =
                                            double.tryParse(val) ?? 0.0;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        item['unit'] as String,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textBrown,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: () {
                          final validItems = draftIngredients
                              .where((e) => ((e['qty'] as num?) ?? 0) > 0)
                              .toList();
                          if (validItems.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Minimal masukkan 1 bahan dengan takaran > 0'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // TODO: Integrasi API -> Simpan resep ke endpoint CodeIgniter 4
                          _store.saveRecipe(
                            id: isEdit ? existingRecipe['id'] as String : null,
                            productName: selectedProduct,
                            yieldInfo: yieldController.text.trim().isEmpty
                                ? '1 Porsi'
                                : yieldController.text.trim(),
                            recipeIngredients: validItems,
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Resep $selectedProduct berhasil disimpan!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: const Text(
                          'Simpan Resep',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PastryAppBar(
        title: 'Kelola Resep & Takaran',
        subtitle: 'Otomatis memotong stok saat Anak Owner mulai produksi',
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _showRecipeFormDialog(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah Resep',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accent),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Setiap kali Anak Owner menekan "Mulai Produksi" pada pesanan, stok bahan baku akan otomatis berkurang sesuai takaran resep dikali jumlah pesanan.',
                      style: TextStyle(fontSize: 11, color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _store.recipes.length,
              itemBuilder: (context, index) {
                final recipe = _store.recipes[index];
                final List<dynamic> ingredients =
                    recipe['ingredients'] as List<dynamic>;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recipe['productName'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                Text(
                                  'Hasil: ${recipe['hasilLabel'] ?? '${recipe['hasilJadi'] ?? 1} ${recipe['satuanHasil'] ?? 'Pcs'}'} • ${recipe['yieldInfo']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.textBrown, size: 20),
                                onPressed: () =>
                                    _showRecipeFormDialog(existingRecipe: recipe),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 20),
                                onPressed: () {
                                  _store.deleteRecipe(recipe['id'] as String);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Resep dihapus')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      ...ingredients.map((ing) {
                        final qty = (ing['qty'] as num).toDouble();
                        final unit = ing['unit'] as String;
                        final stockQty =
                            (ing['stockQty'] as num?)?.toDouble() ?? 0.0;
                        final stockUnit =
                            (ing['stockUnit'] ?? '').toString();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '• ${ing['name']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    if (stockUnit.isNotEmpty)
                                      Text(
                                        '  Stok gudang: ${_store.formatQuantity(stockQty, stockUnit)}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.textBrown,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _store.formatQuantity(qty, unit),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textBrown,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 70),
          ],
        ),
      ),
      ),
    );
  }
}
