import 'package:shared_preferences/shared_preferences.dart';

class DataStore {
  static late SharedPreferences _p;
  static const _themeKey = 'isDarkTheme';

  static Future init() async { _p = await SharedPreferences.getInstance(); }
  static bool getTheme() => _p.getBool(_themeKey) ?? false;
  static Future saveTheme(bool isDark) => _p.setBool(_themeKey, isDark);
}
