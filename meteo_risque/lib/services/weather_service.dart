import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/place.dart';
import '../models/weather_info.dart';

/// API Open-Meteo : gratuite et sans clé API.
class WeatherService {
  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  /// Trouve les coordonnées d'une ville à partir de son nom.
  Future<Place?> geocode(String city) async {
    final url = Uri.parse(
      '$_geocodingUrl?name=${Uri.encodeQueryComponent(city)}&count=1&language=fr&format=json',
    );
    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode} (géocodage)');
    }
    final data = jsonDecode(response.body);
    final results = data['results'] as List?;
    if (results == null || results.isEmpty) return null;

    final r = results.first;
    return Place(
      name: r['name'],
      latitude: (r['latitude'] as num).toDouble(),
      longitude: (r['longitude'] as num).toDouble(),
      region: r['country'] ?? '',
    );
  }

  /// Récupère la météo de plusieurs lieux en UNE seule requête.
  Future<List<WeatherInfo>> fetchWeather(List<Place> places) async {
    final lats = places.map((p) => p.latitude.toStringAsFixed(4)).join(',');
    final lons = places.map((p) => p.longitude.toStringAsFixed(4)).join(',');

    final url = Uri.parse(
      '$_forecastUrl?latitude=$lats&longitude=$lons'
      '&current=temperature_2m,apparent_temperature,precipitation,weather_code,'
      'cloud_cover,relative_humidity_2m,wind_speed_10m,wind_gusts_10m'
      '&daily=precipitation_probability_max,temperature_2m_max,temperature_2m_min'
      '&forecast_days=1&timezone=auto',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Erreur ${response.statusCode} (météo)');
    }

    final data = jsonDecode(response.body);
    // 1 lieu -> un objet JSON ; plusieurs lieux -> une liste d'objets
    final List items = data is List ? data : [data];

    return List.generate(
      places.length,
      (i) => WeatherInfo.fromJson(places[i], items[i]),
    );
  }
}
