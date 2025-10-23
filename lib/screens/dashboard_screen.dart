import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/openweather_service.dart';
import '../models/hive_model.dart';
import '../models/reading_model.dart';
import '../services/auth_services.dart';
import 'hives_screen.dart';
import 'tech_specs_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const DashboardScreen({super.key, required this.onToggleTheme});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final api = ApiService();
  final ow = OpenWeatherService();

  int _reload = 0;   // trigger para recargar ambos FutureBuilder
  int total = 0, ok = 0, warn = 0, fail = 0;
  bool _counting = false;

  void _bump() => setState(() { _reload++; total = ok = warn = fail = 0; });

  // mismas reglas que HivesScreen (si no hay lectura, usar status de la colmena)
  String statusForHive(HiveModel hive, ReadingModel? r) {
    if (r == null) return hive.status;
    if (r.humidity > 20 || r.temperature > 38 || r.activity < 60) return 'FAIL';
    if (r.humidity > 18 || r.temperature > 36) return 'WARN';
    return 'OK';
  }

  Future<void> _countByStatus(List<HiveModel> hives) async {
    if (_counting) return; // evitar duplicados en build
    _counting = true;
    int t=0,o=0,w=0,f=0;
    for (final h in hives) {
      t++;
      final last = await api.getLatestReading(h.id);
      final st = statusForHive(h, last);
      if (st=='OK') o++; else if (st=='WARN') w++; else f++;
    }
    if (!mounted) return;
    setState(() { total=t; ok=o; warn=w; fail=f; _counting=false; });
  }

  void _openFiltered(String? status) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HivesScreen(filterStatus: status)),
    );
    if (changed == true) {
      _bump(); // recarga UI
    }
  }

  Widget _stat(String title, int n, Color c, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CircleAvatar(
                backgroundColor: c,
                radius: 16,
                child: Text('$n', style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BeeTrack — Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _bump),
          IconButton(
            icon: Icon(isDark ? Icons.wb_sunny : Icons.nightlight_round),
            onPressed: widget.onToggleTheme,
          ),
          TextButton(
            onPressed: () async {
              await AuthService.logout();
              if (!mounted) return;
              Navigator.of(context).pop(); // volver a Login
            },
            child: const Text('Salir', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () => _openFiltered(null),
                  icon: const Icon(Icons.hive),
                  label: const Text('Colmenas'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TechSpecsScreen()),
                  ),
                  icon: const Icon(Icons.description),
                  label: const Text('Ficha técnica'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Conteos (se recomputan cuando vienen colmenas)
            Row(
              children: [
                _stat('Colmenas', total, Colors.blueGrey, () => _openFiltered(null)),
                const SizedBox(width: 8),
                _stat('Buen estado', ok, Colors.green, () => _openFiltered('OK')),
                const SizedBox(width: 8),
                _stat('Alerta', warn, Colors.orange, () => _openFiltered('WARN')),
                const SizedBox(width: 8),
                _stat('Crítico', fail, Colors.red, () => _openFiltered('FAIL')),
              ],
            ),
            const SizedBox(height: 16),

            // Clima
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FutureBuilder<Map<String, dynamic>>(
                        key: ValueKey('weather-$_reload'),
                        future: OpenWeatherService().currentWeather(),
                        builder: (ctx, wsnap) {
                          if (wsnap.connectionState == ConnectionState.waiting) {
                            return const Text('Cargando clima...');
                          }
                          if (wsnap.hasError) {
                            return Text('Clima: ${wsnap.error}');
                          }
                          final w = wsnap.data!;
                          final temp = (w['main']['temp'] as num).toStringAsFixed(1);
                          final hum = w['main']['humidity'];
                          final wind = w['wind']['speed'];
                          final place = w['name'];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Clima actual', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('$temp°C', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                              Text('Humedad: $hum%  •  Viento: ${wind} m/s'),
                              Text('Lugar: $place'),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Carga de colmenas y disparo de conteos
                  FutureBuilder<List<HiveModel>>(
                    key: ValueKey('hives-$_reload'),
                    future: api.fetchHives(),
                    builder: (ctx, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      if (snap.hasError) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text('Error en colmenas: ${snap.error}'),
                        );
                      }
                      final hives = snap.data ?? [];
                      if (hives.isEmpty) {
                        // resetea conteos
                        if (total != 0) setState(() { total = ok = warn = fail = 0; });
                        return const SizedBox();
                      }
                      // Recalcula (sin setState async)
                      _countByStatus(hives);
                      return const SizedBox(); // UI principal ya la tienes arriba
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
