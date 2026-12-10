import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/weather_info.dart';
import '../utils/weather_ui.dart';
import '../widgets/city_weather_sheet.dart';

/// Onglet 2 : carte de France avec un marqueur coloré par niveau de risque.
class MapTab extends StatelessWidget {
  final List<WeatherInfo> cities;
  const MapTab({super.key, required this.cities});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          options: const MapOptions(
            initialCenter: LatLng(46.6, 2.4), // centre de la France
            initialZoom: 5.4,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.meteo_risque',
            ),
            MarkerLayer(
              markers: cities.map((w) => _marker(context, w)).toList(),
            ),
          ],
        ),

        // Légende
        Positioned(
          left: 12,
          bottom: 12,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: RiskLevel.values
                    .map((r) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(radius: 7, backgroundColor: r.color),
                            const SizedBox(width: 6),
                            Text(r.label),
                          ],
                        ))
                    .toList(),
              ),
            ),
          ),
        ),

        // Attribution OpenStreetMap (obligatoire)
        const Positioned(
          right: 8,
          bottom: 4,
          child: Text('© OpenStreetMap', style: TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  Marker _marker(BuildContext context, WeatherInfo w) {
    final color = w.riskLevel.color;
    return Marker(
      point: LatLng(w.place.latitude, w.place.longitude),
      width: 90,
      height: 62,
      child: GestureDetector(
        onTap: () => showCityWeather(context, w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white,
                  width: w.place.isUserCity ? 3 : 1.5,
                ),
                boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(weatherIcon(w.weatherCode), color: Colors.white, size: 16),
                  const SizedBox(width: 3),
                  Text(
                    '${w.temperature.round()}°',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Text(
              w.place.isUserCity ? '⭐ ${w.place.name}' : w.place.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.white, blurRadius: 3)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
