import 'package:flutter/material.dart';
import 'package:warungku/models/product_model.dart';
import 'package:warungku/services/product_service.dart';
import 'package:warungku/utils/constants.dart';

class AddEditScreen extends StatefulWidget {
  final Product? product;
  final VoidCallback onSave;
  
  const AddEditScreen({
    super.key,
    this.product,
    required this.onSave,
  });

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ProductService _service = ProductService();
  String? _selectedCategory;
  
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _categoryController.text = widget.product!.category;
      _stockController.text = widget.product!.stock.toString();
      _priceController.text = widget.product!.price.toString();
      _selectedCategory = widget.product!.category;
    } else {
      _selectedCategory = AppConstants.productCategories.first;
      _categoryController.text = AppConstants.productCategories.first;
    }
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await _service.init();
      
      final product = Product(
        id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        stock: int.parse(_stockController.text.trim()),
        price: double.parse(_priceController.text.trim()),
        createdAt: widget.product?.createdAt ?? DateTime.now(),
      );

      if (widget.product != null) {
        await _service.updateProduct(product.id, product);
        _showSnackBar('Produk berhasil diperbarui', Colors.green);
      } else {
        await _service.addProduct(product);
        _showSnackBar('Produk berhasil ditambahkan', Colors.green);
      }

      widget.onSave();
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _calculateTotalValue() {
    try {
      double price = double.tryParse(_priceController.text) ?? 0;
      int stock = int.tryParse(_stockController.text) ?? 0;
      double total = price * stock;
      
      return 'Rp${total.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      )}';
    } catch (e) {
      return 'Rp0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product != null ? 'Edit Produk' : 'Tambah Produk'),
        backgroundColor: AppConstants.cardColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: AppConstants.cardDecoration,
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.shopping_bag,
                            size: 40,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.product != null ? 'Edit Produk' : 'Tambah Produk Baru',
                          style: AppConstants.titleStyle.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.product != null 
                              ? 'Perbarui informasi produk'
                              : 'Isi formulir untuk menambah produk',
                          style: AppConstants.subtitleStyle,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Form Fields
                  _buildFormFields(),
                  const SizedBox(height: 32),

                  // Action Buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        // Nama Produk
        TextFormField(
          controller: _nameController,
          validator: (value) => value!.isEmpty ? 'Nama produk harus diisi' : null,
          style: const TextStyle(color: Colors.white),
          decoration: AppConstants.inputDecoration('Nama Produk').copyWith(
            prefixIcon: Icon(Icons.shopping_bag, color: Colors.grey[400]),
          ),
        ),
        const SizedBox(height: 20),

        // Kategori
        Container(
          decoration: BoxDecoration(
            color: AppConstants.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[700]!),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              dropdownColor: AppConstants.cardColor,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              icon: Icon(Icons.arrow_drop_down, color: Colors.grey[400]),
              items: AppConstants.productCategories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(category),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                  _categoryController.text = value!;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Stok dan Harga
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Stok harus diisi';
                  if (int.tryParse(value) == null) return 'Stok harus angka';
                  if (int.parse(value) < 0) return 'Stok minimal 0';
                  return null;
                },
                style: const TextStyle(color: Colors.white),
                decoration: AppConstants.inputDecoration('Stok').copyWith(
                  prefixIcon: Icon(Icons.inventory, color: Colors.grey[400]),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Harga harus diisi';
                  if (double.tryParse(value) == null) return 'Harga harus angka';
                  if (double.parse(value) <= 0) return 'Harga harus > 0';
                  return null;
                },
                style: const TextStyle(color: Colors.white),
                decoration: AppConstants.inputDecoration('Harga').copyWith(
                  prefixIcon: Icon(Icons.attach_money, color: Colors.grey[400]),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Preview Total
        if (_stockController.text.isNotEmpty && _priceController.text.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nilai Total Inventori',
                      style: AppConstants.cardSubtitleStyle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Harga × Stok',
                      style: AppConstants.cardSubtitleStyle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
                Text(
                  _calculateTotalValue(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Save Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _saveProduct,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              widget.product != null ? 'UPDATE PRODUK' : 'SIMPAN PRODUK',
              style: AppConstants.buttonTextStyle,
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Cancel Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Colors.grey[700]!),
            ),
            child: Text(
              'BATAL',
              style: AppConstants.buttonTextStyle.copyWith(color: Colors.grey[400]),
            ),
          ),
        ),
      ],
    );
  }
}