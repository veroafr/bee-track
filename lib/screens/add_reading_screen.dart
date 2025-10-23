import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/reading_model.dart';

class AddReadingScreen extends StatefulWidget {
  final int hiveId;
  const AddReadingScreen({super.key, required this.hiveId});

  @override
  State<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends State<AddReadingScreen> {
  final ApiService api = ApiService();

  // --- Form ---
  final _formKey = GlobalKey<FormState>();
  final tempCtrl = TextEditingController();
  final humCtrl = TextEditingController();
  final actCtrl = TextEditingController();
  final weightCtrl = TextEditingController();

  // --- Trigger para recargar la lista ---
  int _reload = 0;
  void _bump() => setState(() => _reload++);

  Future<void> _pullToRefresh() async {
    _bump();
  }

  @override
  void dispose() {
    tempCtrl.dispose();
    humCtrl.dispose();
    actCtrl.dispose();
    weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Medición'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _bump),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _pullToRefresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --------- FORMULARIO ----------
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.add_chart),
                          const SizedBox(width: 8),
                          Text('Agregar medición',
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: tempCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Temperatura (°C)',
                          hintText: 'Ej: 35.5',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Obligatorio' : null,
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: humCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Humedad (%)',
                          hintText: 'Ej: 18',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Obligatorio' : null,
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: actCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Actividad (0–100)',
                          hintText: 'Ej: 72',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Obligatorio' : null,
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: weightCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Peso (kg)',
                          hintText: 'Ej: 12.4',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text('Guardar medición'),
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            final ok = await api.addReading(
                              hiveId: widget.hiveId,
                              temperature: double.parse(tempCtrl.text),
                              humidity: double.parse(humCtrl.text),
                              activity: int.parse(actCtrl.text),
                              weight: double.tryParse(weightCtrl.text) ?? 0,
                            );
                            if (!mounted) return;
                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Medición agregada')),
                              );
                              // Limpio el form y recargo la lista (sin setState async)
                              tempCtrl.clear();
                              humCtrl.clear();
                              actCtrl.clear();
                              weightCtrl.clear();
                              _bump();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Error al guardar')),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // --------- LISTA DE MEDICIONES EXISTENTES ----------
            Row(
              children: [
                const Icon(Icons.list),
                const SizedBox(width: 8),
                Text('Registros existentes',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),

            FutureBuilder<List<ReadingModel>>(
              key: ValueKey(_reload), // al cambiar _reload se vuelve a cargar
              future: api.fetchReadings(widget.hiveId),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snap.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text('Error al cargar registros: ${snap.error}'),
                  );
                }
                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Aún no hay mediciones para esta colmena.'),
                  );
                }

                return Column(
                  children: items.map((r) {
                    // Etiqueta visual simple según valores
                    String status;
                    Color color;
                    if (r.humidity > 20 || r.temperature > 38 || r.activity < 60) {
                      status = 'FAIL'; color = Colors.red;
                    } else if (r.humidity > 18 || r.temperature > 36) {
                      status = 'WARN'; color = Colors.orange;
                    } else {
                      status = 'OK'; color = Colors.green;
                    }

                    return Card(
                      color: color.withOpacity(0.08),
                      child: ListTile(
                        title: Text(
                          'Temp: ${r.temperature}°C  •  Hum: ${r.humidity}%  •  Act: ${r.activity}',
                        ),
                        subtitle: Text('Peso: ${r.weight} kg  •  Fecha: ${r.date}'),
                        trailing: Text(
                          status,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
