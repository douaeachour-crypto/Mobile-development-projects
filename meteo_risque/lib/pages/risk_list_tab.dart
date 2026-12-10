import 'package:flutter/material.dart';
import '../models/weather_info.dart';
import '../utils/weather_ui.dart';
import '../widgets/city_weather_sheet.dart';

/// Onglet 3 : liste des villes triées de la plus risquée à la moins risquée.
class RiskListTab extends StatefulWidget {
  final List<WeatherInfo> cities;
  const RiskListTab({super.key, required this.cities});

  @override
  State<RiskListTab> createState() => _RiskListTabState();
}

class _RiskListTabState extends State<RiskListTab> {
  bool _onlyRisky = false; // filtre : seulement modéré + élevé

  @override
  Widget build(BuildContext context) {
    final sorted = [...widget.cities]..sort((a, b) => b.riskScore.compareTo(a.riskScore));
    final shown = _onlyRisky
        ? sorted.where((w) => w.riskLevel != RiskLevel.faible).toList()
        : sorted;
    final riskyCount = sorted.where((w) => w.riskLevel == RiskLevel.eleve).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  riskyCount == 0
                      ? '✅ Aucune zone à risque élevé'
                      : '🚫 $riskyCount zone(s) à éviter',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              FilterChip(
                label: const Text('Zones à risque uniquement'),
                selected: _onlyRisky,
                onSelected: (v) => setState(() => _onlyRisky = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const Center(child: Text('Aucune zone à risque pour le moment 🎉'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final w = shown[i];
                    final color = w.riskLevel.color;
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: color, width: 1.5),
                      ),
                      child: ListTile(
                        onTap: () => showCityWeather(context, w),
                        leading: CircleAvatar(
                          backgroundColor: color.shade100,
                          child: Icon(weatherIcon(w.weatherCode), color: color.shade800),
                        ),
                        title: Text(
                          w.place.isUserCity ? '⭐ ${w.place.name} (ma ville)' : w.place.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(w.reasons.join('  •  ')),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${w.temperature.round()}°C',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              w.riskLevel.label,
                              style: TextStyle(color: color.shade700, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
