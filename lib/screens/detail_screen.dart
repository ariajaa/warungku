import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:warungku/models/product_model.dart';
import 'package:warungku/screens/add_edit_screen.dart';
import 'package:warungku/services/auth_service.dart';
import 'package:warungku/services/product_service.dart';
import 'package:warungku/utils/constants.dart';

class DetailScreen extends StatefulWidget {
  final Product product;
  final VoidCallback onUpdate;

  const DetailScreen({
    super.key,
    required this.product,
    required this.onUpdate,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late ProductService _service;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _service = ProductService();
    _authService = AuthService();
  }

  // FUNGSI TELEPON LANGSUNG
  Future<void> _makePhoneCall() async {
    try {
      String phone = AppConstants.adminPhoneNumber;
      phone = _cleanPhoneNumber(phone);

      print('📞 Menelepon: +$phone');

      // Format URL untuk telepon
      String telUrl = 'tel:+$phone';
      final Uri uri = Uri.parse(telUrl);

      // Coba launch langsung
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error telepon: $e');
      _showError(
        'Tidak dapat melakukan panggilan telepon. Pastikan aplikasi telepon tersedia.',
      );
    }
  }

  // Helper: Bersihkan nomor telepon untuk format internasional
  String _cleanPhoneNumber(String phone) {
    if (phone.isEmpty) return '6285540476991'; // Nomor default

    // Hapus semua karakter non-digit
    String clean = phone.replaceAll(RegExp(r'[^0-9]'), '');

    // Format untuk Indonesia
    if (clean.startsWith('0')) {
      clean = '62${clean.substring(1)}'; // 0812 -> 62812
    } else if (clean.startsWith('8')) {
      clean = '62$clean'; // 812 -> 62812
    }

    // Pastikan dimulai dengan 62 (kode negara Indonesia)
    if (!clean.startsWith('62')) {
      clean = '62$clean';
    }

    return clean;
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _delete() async {
    try {
      await _service.init();

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppConstants.cardColor,
          title: const Text(
            'Hapus Produk',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Yakin ingin menghapus produk ini? Tindakan ini tidak dapat dibatalkan.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                await _service.deleteProduct(widget.product.id);
                widget.onUpdate();
                Navigator.pop(context);
                Navigator.pop(context);
                _showSuccess('Produk berhasil dihapus');
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    } catch (e) {
      _showError('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = _authService.isAdmin();
    double totalValue = widget.product.price * widget.product.stock;

    // Dapatkan nomor bersih untuk ditampilkan
    String cleanPhone = _cleanPhoneNumber(AppConstants.adminPhoneNumber);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: AppConstants.cardColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Product Header Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppConstants.cardDecoration,
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.shopping_bag,
                        size: 50,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.product.name,
                      style: AppConstants.titleStyle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.product.category,
                        style: const TextStyle(
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Product Details Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _buildDetailCard(
                    icon: Icons.attach_money,
                    title: 'Harga Satuan',
                    value: widget.product.formattedPrice,
                    color: Colors.green,
                  ),
                  _buildDetailCard(
                    icon: Icons.inventory,
                    title: 'Stok',
                    value: '${widget.product.stock} unit',
                    color: widget.product.stock > 10
                        ? Colors.blue
                        : Colors.orange,
                  ),
                  _buildDetailCard(
                    icon: Icons.calculate,
                    title: 'Nilai Total',
                    value:
                        'Rp${totalValue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    color: AppConstants.primaryColor,
                  ),
                  _buildDetailCard(
                    icon: Icons.calendar_today,
                    title: 'Ditambahkan',
                    value:
                        '${widget.product.createdAt.day}/${widget.product.createdAt.month}/${widget.product.createdAt.year}',
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stock Status
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppConstants.cardDecoration,
                child: Row(
                  children: [
                    Icon(
                      widget.product.stock > 10
                          ? Icons.check_circle
                          : Icons.warning,
                      color: widget.product.stock > 10
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.product.stock > 10
                            ? 'Stok aman (>10 unit)'
                            : 'Stok menipis! Perlu restok',
                        style: TextStyle(
                          color: widget.product.stock > 10
                              ? Colors.green
                              : Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons (Role-based)
              isAdmin ? _buildAdminActions() : _buildPembeliActions(cleanPhone),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      decoration: AppConstants.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppConstants.cardSubtitleStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminActions() {
    return Column(
      children: [
        // Edit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditScreen(
                    product: widget.product,
                    onSave: widget.onUpdate,
                  ),
                ),
              );
              widget.onUpdate();
            },
            icon: const Icon(Icons.edit, color: Colors.white),
            label: const Text('Edit Produk'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Delete Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text(
              'Hapus Produk',
              style: TextStyle(color: Colors.red),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Share Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              String shareText =
                  '''
📋 *DETAIL PRODUK WARUNGKU*

Nama: ${widget.product.name}
Kategori: ${widget.product.category}
Harga: ${widget.product.formattedPrice}
Stok: ${widget.product.stock} unit
Nilai Total: Rp${(widget.product.price * widget.product.stock).toInt()}

_Dikirim dari Aplikasi WarungKu_
              ''';
              Share.share(shareText);
            },
            icon: const Icon(Icons.share, color: Colors.blue),
            label: const Text('Bagikan', style: TextStyle(color: Colors.blue)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.blue),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPembeliActions(String cleanPhone) {
    return Column(
      children: [
        // Telepon Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _makePhoneCall,
            icon: const Icon(Icons.phone, color: Colors.white),
            label: const Text('Telepon Admin'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0088CC), // Warna biru telepon
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Share Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              String shareText =
                  '''
📋 *DETAIL PRODUK WARUNGKU*

Nama: ${widget.product.name}
Kategori: ${widget.product.category}
Harga: ${widget.product.formattedPrice}
Stok: ${widget.product.stock} unit
Telepon Admin: +$cleanPhone

_Dikirim dari Aplikasi WarungKu_
              ''';
              Share.share(shareText);
            },
            icon: const Icon(Icons.share, color: Colors.white70),
            label: const Text(
              'Bagikan',
              style: TextStyle(color: Colors.white70),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.white70),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Info Kontak Admin
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.contact_phone, color: Colors.blue, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Kontak Admin',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.phone, size: 16, color: Colors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nomor Telepon:',
                          style: TextStyle(color: Colors.blue, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+$cleanPhone',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: '+$cleanPhone'));
                      _showSuccess('Nomor telepon disalin!');
                    },
                    icon: const Icon(
                      Icons.content_copy,
                      size: 16,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Klik tombol "Telepon Admin" di atas untuk menghubungi langsung',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
