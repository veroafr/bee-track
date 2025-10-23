import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/hive_model.dart';
import '../models/reading_model.dart';
import 'add_hive_screen.dart';
import 'add_reading_screen.dart';

class HivesScreen extends StatefulWidget {
  final String? filterStatus; // null = todas, 'OK','WARN','FAIL'
  const HivesScreen({super.key, this.filterStatus});

  @override
  State<HivesScreen> createState() => _HivesScreenState();
}

class _HivesScreenState extends State<HivesScreen> {
  final api = ApiService();
  int _reload = 0; // trigger para forzar que FutureBuilder se regenere

  void _bump() => setState(() => _reload++);

  Future<void> _pullToRefresh() async {
    _bump();
  }

  Color _colorFor(String s) {
    if (s == 'OK') return Colors.green;
    if (s == 'WARN') return Colors.orange;
    return Colors.red;
  }

  // Reglas: sin lectura => mantener status base de la colmena (OK)
  String statusForHive(HiveModel hive, ReadingModel? r) {
    if (r == null) return hive.status;
    if (r.humidity > 20 || r.temperature > 38 || r.activity < 60) return 'FAIL';
    if (r.humidity > 18 || r.temperature > 36) return 'WARN';
    return 'OK';
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.filterStatus == null ? 'Colmenas' : 'Colmenas — ${widget.filterStatus}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _bump),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _pullToRefresh,
        child: FutureBuilder<List<HiveModel>>(
          key: ValueKey(_reload),           // forza recarga real
          future: api.fetchHives(),         // no guardamos Future en el estado
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final hives = snap.data ?? [];
            if (hives.isEmpty) return const Center(child: Text('No hay colmenas'));

            return ListView.builder(
              itemCount: hives.length,
              itemBuilder: (context, i) {
                final h = hives[i];
                return FutureBuilder<ReadingModel?>(
                  key: ValueKey('${h.id}-$_reload'),
                  future: api.getLatestReading(h.id),
                  builder: (c, rs) {
                    final st = statusForHive(h, rs.data);
                    if (widget.filterStatus != null && widget.filterStatus != st) {
                      return const SizedBox.shrink();
                    }
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.hive, color: _colorFor(st)),
                        title: Text(h.name),
                        subtitle: Text('${h.location}  •  Estado: $st'),
                        onTap: () async {
                          final added = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddReadingScreen(hiveId: h.id)),
                          );
                          if (added == true) _bump();
                        },
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'edit') {
                              final name = await showDialog<String>(
                                context: context,
                                builder: (_) {
                                  final ctrl = TextEditingController(text: h.name);
                                  return AlertDialog(
                                    title: const Text('Editar colmena'),
                                    content: TextField(
                                      controller: ctrl,
                                      decoration: const InputDecoration(labelText: 'Nombre'),
                                    ),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                                      FilledButton(onPressed: () => Navigator.pop(context, ctrl.text), child: const Text('Guardar')),
                                    ],
                                  );
                                },
                              );
                              if (name != null) {
                                final updated = HiveModel(
                                  id: h.id, name: name, location: h.location, notes: h.notes, status: h.status,
                                );
                                final ok = await api.updateHive(updated);
                                if (ok) _bump();
                              }
                            } else if (v == 'delete') {
                              final conf = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text('Eliminar colmena'),
                                  content: const Text('¿Seguro que quieres eliminar esta colmena? Se borrarán sus mediciones.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
                                  ],
                                ),
                              );
                              if (conf == true) {
                                final ok = await api.deleteHive(h.id);
                                if (ok) _bump();
                              }
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Editar')),
                            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddHiveScreen()),
          );
          if (added == true) _bump();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
