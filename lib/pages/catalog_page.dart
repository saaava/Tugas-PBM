import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tugas_pbm/models/product.dart';
import 'package:tugas_pbm/services/api_service.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _token = '';
  String _userName = '';
  List<Product> _products = [];
  bool _isLoading = true;

  static const Color _accent = Color(0xFF00E5FF);
  static const Color _bg = Color(0xFF0D0D0D);
  static const Color _surface = Color(0xFF1A1A1A);
  static const Color _surfaceAlt = Color(0xFF222222);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await _storage.read(key: 'token') ?? '';
    final userJson = await _storage.read(key: 'user') ?? '{}';
    final user = jsonDecode(userJson) as Map<String, dynamic>;

    setState(() {
      _token = token;
      _userName = user['name'] ?? '';
    });

    await _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await ApiService.getProducts(_token);
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Gagal memuat produk: $e', isError: true);
    }
  }

  Future<void> _logout() async {
    await _storage.deleteAll();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tambah Produk',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              _modalTextField(nameCtrl, 'Nama Produk', Icons.shopping_bag_outlined),
              const SizedBox(height: 14),
              _modalTextField(priceCtrl, 'Harga (Rp)', Icons.payments_outlined,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 14),
              _modalTextField(descCtrl, 'Deskripsi', Icons.description_outlined, maxLines: 3),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.isEmpty ||
                              priceCtrl.text.isEmpty ||
                              descCtrl.text.isEmpty) {
                            _showSnackBar('Semua field wajib diisi', isError: true);
                            return;
                          }
                          final price = int.tryParse(priceCtrl.text);
                          if (price == null) {
                            _showSnackBar('Harga harus berupa angka', isError: true);
                            return;
                          }
                          setModalState(() => isLoading = true);

                          final result = await ApiService.createProduct(
                            _token,
                            nameCtrl.text.trim(),
                            price,
                            descCtrl.text.trim(),
                          );

                          setModalState(() => isLoading = false);

                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);

                          if (result['success'] == true) {
                            _showSnackBar('Produk berhasil disimpan');
                            _fetchProducts();
                          } else {
                            _showSnackBar(result['message'], isError: true);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Text('Simpan Produk',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSubmitDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final githubCtrl = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.amber, size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Submit Tugas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Pastikan data sudah benar sebelum submit!',
                  style: TextStyle(fontSize: 12, color: Colors.amber.withOpacity(0.7)),
                ),
                const SizedBox(height: 20),
                _modalTextField(nameCtrl, 'Nama Produk', Icons.shopping_bag_outlined),
                const SizedBox(height: 14),
                _modalTextField(priceCtrl, 'Harga (Rp)', Icons.payments_outlined,
                    keyboardType: TextInputType.number),
                const SizedBox(height: 14),
                _modalTextField(descCtrl, 'Deskripsi', Icons.description_outlined, maxLines: 2),
                const SizedBox(height: 14),
                _modalTextField(githubCtrl, 'URL GitHub Repository', Icons.code_rounded),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (nameCtrl.text.isEmpty ||
                                priceCtrl.text.isEmpty ||
                                descCtrl.text.isEmpty ||
                                githubCtrl.text.isEmpty) {
                              _showSnackBar('Semua field wajib diisi', isError: true);
                              return;
                            }
                            final price = int.tryParse(priceCtrl.text);
                            if (price == null) {
                              _showSnackBar('Harga harus berupa angka', isError: true);
                              return;
                            }
                            setModalState(() => isLoading = true);

                            final result = await ApiService.submitTugas(
                              _token,
                              nameCtrl.text.trim(),
                              price,
                              descCtrl.text.trim(),
                              githubCtrl.text.trim(),
                            );

                            setModalState(() => isLoading = false);

                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);

                            if (result['success'] == true) {
                              _showSnackBar('Tugas berhasil disubmit! 🎉');
                            } else {
                              _showSnackBar(result['message'], isError: true);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                          )
                        : const Text('Submit Tugas',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteProduct(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk', style: TextStyle(color: Colors.white)),
        content: Text(
          'Yakin ingin menghapus "$name"?',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: TextStyle(color: Colors.white.withOpacity(0.5))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await ApiService.deleteProduct(_token, id);
    if (result['success'] == true) {
      _showSnackBar('Produk dihapus');
      _fetchProducts();
    } else {
      _showSnackBar(result['message'], isError: true);
    }
  }

  Widget _modalTextField(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.4), size: 18),
        filled: true,
        fillColor: _surfaceAlt,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  String _formatPrice(double price) {
    final str = price.toInt().toString();
    final result = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result.write('.');
      result.write(str[i]);
      count++;
    }
    return 'Rp ${result.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Katalog Produk',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (_userName.isNotEmpty)
              Text(
                _userName,
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.45)),
              ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _showSubmitDialog,
            icon: const Icon(Icons.send_rounded, size: 16, color: Colors.amber),
            label: const Text(
              'Submit',
              style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            onPressed: _logout,
            icon: Icon(Icons.logout_rounded, color: Colors.white.withOpacity(0.5), size: 20),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _accent, strokeWidth: 2),
            )
          : _products.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchProducts,
                  color: _accent,
                  backgroundColor: _surface,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      // Akses data menggunakan mekanisme indeks
                      final item = _products[index];
                      return _buildProductCard(item);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductDialog,
        backgroundColor: _accent,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.add_rounded, size: 26),
      ),
    );
  }

  Widget _buildProductCard(Product item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.inventory_2_outlined, color: _accent, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatPrice(item.price),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _accent,
                    ),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.45),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () => _deleteProduct(item.id, item.name),
              icon: Icon(Icons.delete_outline_rounded,
                  color: Colors.red.withOpacity(0.7), size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 64, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 16),
          Text(
            'Belum ada produk',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tombol + untuk menambah produk',
            style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.25)),
          ),
        ],
      ),
    );
  }
}

const Color _surfaceAlt = Color(0xFF222222);