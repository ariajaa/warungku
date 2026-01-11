import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class ProductService {
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;
  ProductService._internal();

  SharedPreferences? _prefs;
  static const String _productsKey = 'warungku_products';

  // Inisialisasi - WAJIB dipanggil sebelum menggunakan service
  Future<void> init() async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
      // Tambah data dummy jika belum ada
      if (!_prefs!.containsKey(_productsKey)) {
        await _addSampleProducts();
      }
    }
  }

  // Pastikan _prefs sudah diinisialisasi
  void _ensureInitialized() {
    if (_prefs == null) {
      throw Exception(
        'ProductService belum diinisialisasi. Panggil init() terlebih dahulu.',
      );
    }
  }

  // Tambah data sample untuk demo
  Future<void> _addSampleProducts() async {
    _ensureInitialized();

    List<Product> sampleProducts = [
      Product(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Indomie Goreng',
        category: 'Makanan',
        stock: 50,
        price: 3000,
        createdAt: DateTime.now(),
      ),
      Product(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        name: 'Aqua 600ml',
        category: 'Minuman',
        stock: 100,
        price: 4000,
        createdAt: DateTime.now(),
      ),
      Product(
        id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
        name: 'Chitato',
        category: 'Snack',
        stock: 30,
        price: 12000,
        createdAt: DateTime.now(),
      ),
    ];

    await _saveProducts(sampleProducts);
  }

  // CREATE - Tambah produk
  Future<void> addProduct(Product product) async {
    _ensureInitialized();
    List<Product> products = await getAllProducts();
    products.add(product);
    await _saveProducts(products);
  }

  // READ - Ambil semua produk
  Future<List<Product>> getAllProducts() async {
    _ensureInitialized();
    String? jsonData = _prefs!.getString(_productsKey);
    if (jsonData == null) return [];

    List<dynamic> decoded = jsonDecode(jsonData);
    return decoded.map((item) => Product.fromMap(item)).toList();
  }

  // READ - Filter by kategori
  Future<List<Product>> getProductsByCategory(String category) async {
    _ensureInitialized();
    List<Product> allProducts = await getAllProducts();
    return allProducts.where((p) => p.category == category).toList();
  }

  // UPDATE - Edit produk
  Future<void> updateProduct(String productId, Product updatedProduct) async {
    _ensureInitialized();
    List<Product> products = await getAllProducts();
    int index = products.indexWhere((p) => p.id == productId);

    if (index != -1) {
      products[index] = updatedProduct;
      await _saveProducts(products);
    }
  }

  // DELETE - Hapus produk
  Future<void> deleteProduct(String productId) async {
    _ensureInitialized();
    List<Product> products = await getAllProducts();
    products.removeWhere((p) => p.id == productId);
    await _saveProducts(products);
  }

  // Cari produk
  Future<List<Product>> searchProducts(String query) async {
    _ensureInitialized();
    List<Product> allProducts = await getAllProducts();
    return allProducts.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
          product.category.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Update stok
  Future<void> updateStock(String productId, int newStock) async {
    _ensureInitialized();
    List<Product> products = await getAllProducts();
    int index = products.indexWhere((p) => p.id == productId);

    if (index != -1) {
      products[index].stock = newStock;
      await _saveProducts(products);
    }
  }

  // Simpan ke SharedPreferences
  Future<void> _saveProducts(List<Product> products) async {
    _ensureInitialized();
    List<Map<String, dynamic>> maps = products.map((p) => p.toMap()).toList();
    String jsonData = jsonEncode(maps);
    await _prefs!.setString(_productsKey, jsonData);
  }
}
