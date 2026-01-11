// Model data produk/barang warung
class Product {
  String id;
  String name;
  String category;
  int stock;
  double price;
  DateTime createdAt;
  String? imagePath; // Optional: path untuk gambar produk
  
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.stock,
    required this.price,
    required this.createdAt,
    this.imagePath,
  });
  
  // Konversi dari Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      stock: map['stock'],
      price: map['price'],
      createdAt: DateTime.parse(map['createdAt']),
      imagePath: map['imagePath'],
    );
  }
  
  // Konversi ke Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'stock': stock,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
      'imagePath': imagePath,
    };
  }
  
  // Format harga dengan pemisah ribuan
  String get formattedPrice {
    return 'Rp${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }
}