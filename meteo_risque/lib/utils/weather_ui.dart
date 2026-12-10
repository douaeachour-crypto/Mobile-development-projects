import 'package:flutter/material.dart';
import '../models/weather_info.dart';

/// Texte en français pour chaque code météo WMO.
String weatherDescription(int code) {
  if (code == 0) return 'Ciel dégagé';
  if (code == 1) return 'Plutôt dégagé';
  if (code == 2) return 'Partiellement nuageux';
  if (code == 3) return 'Couvert';
  if (code == 45 || code == 48) return 'Brouillard';
  if (code >= 51 && code <= 55) return 'Bruine';
  if (code == 56 || code == 57) return 'Bruine verglaçante';
  if (code == 61) return 'Pluie faible';
  if (code == 63) return 'Pluie modérée';
  if (code == 65) return 'Forte pluie';
  if (code == 66 || code == 67) return 'Pluie verglaçante';
  if (code >= 71 && code <= 77) return 'Neige';
  if (code >= 80 && code <= 82) return 'Averses';
  if (code == 85 || code == 86) return 'Averses de neige';
  if (code >= 95) return 'Orage';
  return 'Inconnu';
}

IconData weatherIcon(int code) {
  if (code <= 1) return Icons.wb_sunny;
  if (code == 2) return Icons.wb_cloudy_outlined;
  if (code == 3) return Icons.cloud;
  if (code == 45 || code == 48) return Icons.foggy;
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) return Icons.ac_unit;
  if (code >= 95) return Icons.thunderstorm;
  return Icons.water_drop; // pluie / bruine / averses
}

extension RiskLevelUi on RiskLevel {
  String get label => switch (this) {
        RiskLevel.faible => 'Risque faible',
        RiskLevel.modere => 'Risque modéré',
        RiskLevel.eleve => 'Risque élevé',
      };

  MaterialColor get color => switch (this) {
        RiskLevel.faible => Colors.green,
        RiskLevel.modere => Colors.orange,
        RiskLevel.eleve => Colors.red,
      };

  IconData get icon => switch (this) {
        RiskLevel.faible => Icons.check_circle,
        RiskLevel.modere => Icons.warning_amber_rounded,
        RiskLevel.eleve => Icons.dangerous,
      };
}
