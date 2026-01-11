import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:warungku/services/auth_service.dart';
import 'package:warungku/screens/login_screen.dart';
import 'package:warungku/utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _logout(BuildContext context) async {
    await AuthService().logout();
    // ignore: use_build_context_synchronously
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationLegalese: '© 2024 - Aplikasi Pengelola Warung\nDibuat untuk Tugas Mobile Programming',
      children: const [
        SizedBox(height: 16),
        Text(
          'Fitur Utama:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text('• Kelola produk dan stok (Admin)'),
        Text('• Lihat produk dan pesan via WA (Pembeli)'),
        Text('• Multi role (admin & pembeli)'),
        Text('• WhatsApp Integration'),
        Text('• Bottom Navigation Bar'),
        SizedBox(height: 16),
        Text(
          'Login Demo:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text('Admin: admin / admin123'),
        Text('Pembeli: pembeli / pembeli123'),
      ],
    );
  }

  void _shareApp(BuildContext context) {
    String shareText = '''
📱 *${AppConstants.appName}*

Aplikasi pengelola warung yang mudah dan praktis!

Fitur:
• Kelola produk dan stok (Admin)
• Lihat produk dan pesan via WA (Pembeli)
• Multi role system
• WhatsApp Integration

Download sekarang!
    ''';
    Share.share(shareText);
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    
    return Container(
      decoration: const BoxDecoration(
        gradient: AppConstants.mainGradient,
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // User Info Card
            Card(
              color: Colors.white.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Akun',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      authService.getUsername(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authService.isAdmin() ? 'Admin' : 'Pembeli',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Settings List
            Card(
              color: Colors.white.withOpacity(0.1),
              child: Column(
                children: [
                  // About
                  ListTile(
                    leading: const Icon(Icons.info, color: Colors.white70),
                    title: const Text('Tentang Aplikasi', style: TextStyle(color: Colors.white)),
                    onTap: () => _showAbout(context),
                  ),
                  const Divider(color: Colors.white30, height: 1),
                  
                  // Share App
                  ListTile(
                    leading: const Icon(Icons.share, color: Colors.white70),
                    title: const Text('Bagikan Aplikasi', style: TextStyle(color: Colors.white)),
                    onTap: () => _shareApp(context),
                  ),
                  const Divider(color: Colors.white30, height: 1),
                  
                  // Logout
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Keluar', style: TextStyle(color: Colors.red)),
                    onTap: () => _logout(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // App Info
            Card(
              color: Colors.white.withOpacity(0.1),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Aplikasi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      '• Menggunakan SharedPreferences untuk penyimpanan lokal',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '• Dua role: Admin (CRUD) dan Pembeli (Read + WA)',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '• Fitur WhatsApp langsung dari detail produk',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      '• Tampilan responsive dengan Bottom Navigation',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}