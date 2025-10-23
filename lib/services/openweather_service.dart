import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';

class OpenWeatherService {
  Future<Map<String, dynamic>> currentWeather() async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
      '?lat=$owLat&lon=$owLon&units=metric&lang=es&appid=$openWeatherApiKey'
    );
    final r = await http.get(url);
    if (r.statusCode == 200) {
      return jsonDecode(r.body);
    }
    throw Exception('OpenWeather error ${r.statusCode}');
  }
}
