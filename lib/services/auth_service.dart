import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // JANGAN pakai late, tapi nullable dengan null-check
  SharedPreferences? _prefs;

  // Inisialisasi SharedPreferences
  static Future<void> init() async {
    _instance._prefs = await SharedPreferences.getInstance();
  }

  // Helper untuk memastikan _prefs sudah diinisialisasi
  SharedPreferences get _safePrefs {
    if (_prefs == null) {
      throw Exception(
        'AuthService belum diinisialisasi. Panggil AuthService.init() terlebih dahulu.',
      );
    }
    return _prefs!;
  }

  // Login dengan validasi
  Future<bool> login(String username, String password) async {
    // Pastikan _prefs sudah diinisialisasi
    if (_prefs == null) {
      await init();
    }

    // Cek credentials
    if (AppConstants.userCredentials.containsKey(username) &&
        AppConstants.userCredentials[username] == password) {
      await _safePrefs.setBool('isLoggedIn', true);
      await _safePrefs.setString('username', username);
      await _safePrefs.setString('role', username); // 'admin' atau 'pembeli'
      return true;
    }
    return false;
  }

  // Cek status login
  bool isLoggedIn() {
    try {
      return _safePrefs.getBool('isLoggedIn') ?? false;
    } catch (e) {
      // Jika error, anggap belum login
      print('Error checking login status: $e');
      return false;
    }
  }

  // Get username
  String getUsername() {
    try {
      return _safePrefs.getString('username') ?? 'Pengguna';
    } catch (e) {
      print('Error getting username: $e');
      return 'Pengguna';
    }
  }

  // Get role
  String getRole() {
    try {
      return _safePrefs.getString('role') ?? 'pembeli';
    } catch (e) {
      print('Error getting role: $e');
      return 'pembeli';
    }
  }

  // Cek jika admin
  bool isAdmin() {
    return getRole() == 'ari';
  }

  // Logout
  Future<void> logout() async {
    try {
      await _safePrefs.setBool('isLoggedIn', false);
      await _safePrefs.remove('username');
      await _safePrefs.remove('role');
    } catch (e) {
      print('Error logging out: $e');
    }
  }
}
