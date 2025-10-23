import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _keyLogged = 'isLogged';

  static Future<bool> login(String user, String pass) async {
    // Demo: hardcodeado
    if (user == 'admin@beetrack' && pass == 'Bee2025!') {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_keyLogged, true);
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_keyLogged);
  }

  static Future<bool> isLogged() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_keyLogged) ?? false;
  }
}
