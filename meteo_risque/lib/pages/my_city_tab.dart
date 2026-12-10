import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/weather_info.dart';
import '../utils/advice.dart';
import '../utils/weather_ui.dart';

/// Onglet 1 : météo de ma ville + risque + conseils personnalisés.
class MyCityTab extends StatelessWidget {
  final UserProfile profile;
  final WeatherInfo weather;
  final Future<void> Function() onRefresh;

  const MyCityTab({
    super.key,
    required this.profile,
    required this.weather,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final w = weather;
    final risk = w.riskLevel;
    final advice = buildAdvice(profile, w);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Carte principale ----------
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [risk.color.shade400, risk.color.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📍 ${profile.neighborhood}, ${profile.city}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(weatherIcon(w.weatherCode), color: Colors.white, size: 64),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${w.temperature.round()}°C',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          weatherDescription(w.weatherCode),
                          style: const TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        Text(
                          'Ressenti ${w.apparentTemperature.round()}°  •  '
                          'Min ${w.tempMin.round()}° / Max ${w.tempMax.round()}°',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(risk.icon, color: risk.color, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        risk.label,
                        style: TextStyle(color: risk.color, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------- Détails ----------
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _detail(Icons.water_drop, 'Pluie', '${w.precipitation} mm'),
              _detail(Icons.umbrella, 'Proba. pluie', '${w.rainProbability} %'),
              _detail(Icons.air, 'Vent', '${w.windSpeed.round()} km/h'),
              _detail(Icons.storm, 'Rafales', '${w.windGusts.round()} km/h'),
              _detail(Icons.cloud, 'Nuages', '${w.cloudCover} %'),
              _detail(Icons.opacity, 'Humidité', '${w.humidity} %'),
            ],
          ),

          // ---------- Pourquoi ce risque ----------
          const SizedBox(height: 20),
          _title('⚠️ Pourquoi ce niveau de risque ?'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: w.reasons
                    .map((r) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(r, style: const TextStyle(fontSize: 15)),
                        ))
                    .toList(),
              ),
            ),
          ),

          // ---------- Conseils ----------
          const SizedBox(height: 20),
          _title('💡 Conseils pour vous'),
          ...advice.map((a) => Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(a, style: const TextStyle(fontSize: 15)),
                ),
              )),

          // ---------- Profil ----------
          const SizedBox(height: 20),
          _title('👤 Mon profil'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.home),
                  title: Text(profile.housingType),
                  subtitle: Text(profile.housingType == 'Maison'
                      ? 'Maison'
                      : profile.floor == 0
                          ? 'Rez-de-chaussée'
                          : 'Étage ${profile.floor}'),
                ),
                ListTile(
                  leading: const Icon(Icons.directions_walk),
                  title: const Text('Activités'),
                  subtitle: Text(profile.activities.join(', ')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(IconData icon, String label, String value) => Container(
        width: 108,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      );

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      );
}
