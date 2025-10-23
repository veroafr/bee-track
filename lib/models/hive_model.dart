import 'reading_model.dart';

class HiveModel {
  final int id;
  final String name;
  final String location;
  final String notes;
  final String status; // 'OK','WARN','FAIL' (valor por defecto en DB: OK)

  HiveModel({
    required this.id,
    required this.name,
    required this.location,
    required this.notes,
    required this.status,
  });

  factory HiveModel.fromJson(Map<String, dynamic> j) => HiveModel(
    id: int.parse(j['id'].toString()),
    name: j['name']?.toString() ?? '',
    location: j['location']?.toString() ?? '',
    notes: j['notes']?.toString() ?? '',
    status: j['status']?.toString() ?? 'OK',
  );
}

/// Reglas simples:
/// - Si NO hay lectura => usamos el status de la colmena (por defecto OK)
/// - WARN: humedad > 18 o temperatura > 36
/// - FAIL: humedad > 20 o temperatura > 38 o actividad < 60
String statusForHive(HiveModel hive, ReadingModel? r) {
  if (r == null) return hive.status; // <- ya no marca WARN por defecto
  if (r.humidity > 20 || r.temperature > 38 || r.activity < 60) return 'FAIL';
  if (r.humidity > 18 || r.temperature > 36) return 'WARN';
  return 'OK';
}
