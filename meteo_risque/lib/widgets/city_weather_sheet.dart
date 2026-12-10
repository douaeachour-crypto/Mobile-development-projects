import 'package:flutter/material.dart';
import '../models/weather_info.dart';
import '../utils/weather_ui.dart';

/// Fenêtre du bas avec le détail d'une ville (ouverte depuis la carte ou la liste).
void showCityWeather(BuildContext context, WeatherInfo w) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(weatherIcon(w.weatherCode), size: 44, color: w.riskLevel.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.place.isUserCity ? '${w.place.name} (ma ville)' : w.place.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(w.place.region, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              Text(
                '${w.temperature.round()}°C',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${weatherDescription(w.weatherCode)}  •  Pluie ${w.precipitation} mm  •  '
            'Rafales ${w.windGusts.round()} km/h  •  Nuages ${w.cloudCover} %',
          ),
          const SizedBox(height: 12),
          Chip(
            avatar: Icon(w.riskLevel.icon, color: w.riskLevel.color),
            label: Text(w.riskLevel.label),
          ),
          const SizedBox(height: 8),
          ...w.reasons.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(r),
              )),
        ],
      ),
    ),
  );
}
