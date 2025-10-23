import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'utils/data_store.dart';
import 'services/auth_services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataStore.init();
  runApp(const BeeTrackApp());
}

class BeeTrackApp extends StatefulWidget {
  const BeeTrackApp({super.key});
  @override
  State<BeeTrackApp> createState() => _BeeTrackAppState();
}

class _BeeTrackAppState extends State<BeeTrackApp> {
  ThemeMode _theme = DataStore.getTheme() ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme(){
    setState(()=> _theme = _theme==ThemeMode.light? ThemeMode.dark: ThemeMode.light);
    DataStore.saveTheme(_theme==ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AuthService.isLogged(),
      builder: (ctx, snap) {
        final start = (snap.data ?? false) ? DashboardScreen(onToggleTheme: toggleTheme) : LoginScreen(onLogin: (){ setState((){}); });
        return MaterialApp(
          title: 'BeeTrack',
          debugShowCheckedModeBanner: false,
          themeMode: _theme,
          theme: ThemeData(colorSchemeSeed: const Color(0xFFF7C948), brightness: Brightness.light, useMaterial3: true),
          darkTheme: ThemeData(colorSchemeSeed: const Color(0xFFF7C948), brightness: Brightness.dark, useMaterial3: true),
          home: start,
        );
      }
    );
  }
}
