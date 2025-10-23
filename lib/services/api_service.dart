import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';
import '../models/hive_model.dart';
import '../models/reading_model.dart';

class ApiService {
  // ====== COLMENAS ======
  Future<List<HiveModel>> fetchHives() async {
    final r = await http.get(Uri.parse('$apiBaseUrl/get_hives.php'));
    if (r.statusCode != 200) throw Exception('Error al obtener colmenas');
    final data = jsonDecode(r.body);
    return List<HiveModel>.from(data.map((e) => HiveModel.fromJson(e)));
  }

  Future<bool> addHive(String name, String location, String notes) async {
    final body = jsonEncode({"name": name, "location": location, "notes": notes});
    final r = await http.post(
      Uri.parse('$apiBaseUrl/add_hive.php'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    final d = jsonDecode(r.body);
    return d['success'] == true;
  }

  Future<bool> updateHive(HiveModel h) async {
    final body = jsonEncode({
      "id": h.id,
      "name": h.name,
      "location": h.location,
      "notes": h.notes,
      "status": h.status
    });
    final r = await http.post(
      Uri.parse('$apiBaseUrl/update_hive.php'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    final d = jsonDecode(r.body);
    return d['success'] == true;
  }

  Future<bool> deleteHive(int id) async {
    final r = await http.post(
      Uri.parse('$apiBaseUrl/delete_hive.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"id": id}),
    );
    final d = jsonDecode(r.body);
    return d['success'] == true;
  }

  Future<ReadingModel?> getLatestReading(int hiveId) async {
    final r = await http.get(Uri.parse('$apiBaseUrl/get_latest_reading.php?hive_id=$hiveId'));
    if (r.statusCode != 200) throw Exception('Error última lectura');
    final d = jsonDecode(r.body);
    if (d == null) return null;
    return ReadingModel.fromJson(d);
  }

  // ====== MEDICIONES ======
  Future<List<ReadingModel>> fetchReadings(int hiveId) async {
    final r = await http.get(Uri.parse('$apiBaseUrl/get_readings.php?hive_id=$hiveId'));
    if (r.statusCode != 200) throw Exception('Error al obtener mediciones');
    final data = jsonDecode(r.body);
    return List<ReadingModel>.from(data.map((e) => ReadingModel.fromJson(e)));
  }

  Future<bool> addReading({
    required int hiveId,
    required double temperature,
    required double humidity,
    required int activity,
    required double weight,
  }) async {
    final body = jsonEncode({
      "hive_id": hiveId,
      "temperature": temperature,
      "humidity": humidity,
      "activity": activity,
      "weight": weight,
    });
    final r = await http.post(
      Uri.parse('$apiBaseUrl/add_reading.php'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    final d = jsonDecode(r.body);
    return d['success'] == true;
  }
}
