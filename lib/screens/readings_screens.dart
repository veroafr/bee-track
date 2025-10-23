import 'package:flutter/material.dart';
import '../models/hive_model.dart';
import '../models/reading_model.dart';
import '../services/api_service.dart';
import 'add_reading_screen.dart';

class ReadingsScreen extends StatefulWidget {
  final HiveModel hive;
  const ReadingsScreen({super.key, required this.hive});

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  final api = ApiService();
  int _reload = 0;

  void _bump() => setState(() => _reload++);

  String statusForHive(HiveModel hive, ReadingModel? r) {
    if (r == null) return hive.status;
    if (r.humidity > 20 || r.temperature > 38 || r.activity < 60) return 'FAIL';
    if (r.humidity > 18 || r.temperature > 36) return 'WARN';
    return 'OK';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mediciones — ${widget.hive.name}'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _bump)],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _bump(),
        child: FutureBuilder<List<ReadingModel>>(
          key: ValueKey(_reload),
          future: api.fetchReadings(widget.hive.id),
          builder: (c, s) {
            if (s.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.hasError) return Center(child: Text('Error: ${s.error}'));
            final items = s.data ?? [];
            if (items.isEmpty) return const Center(child: Text('Sin mediciones'));
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (c, i) {
                final r = items[i];
                final st = statusForHive(widget.hive, r);
                final color = st == 'OK'
                    ? Colors.green
                    : (st == 'WARN' ? Colors.orange : Colors.red);
                return Card(
                  color: color.withOpacity(0.12),
                  child: ListTile(
                    title: Text('Temp: ${r.temperature}°C • Hum: ${r.humidity}% • Act: ${r.activity}'),
                    subtitle: Text('Peso: ${r.weight} kg • Fecha: ${r.date}'),
                    trailing: Text(st, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                  ),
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
            MaterialPageRoute(builder: (_) => AddReadingScreen(hiveId: widget.hive.id)),
          );
          if (added == true) _bump();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
