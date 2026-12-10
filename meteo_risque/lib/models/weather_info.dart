import 'place.dart';

enum RiskLevel { faible, modere, eleve }

/// Météo actuelle d'un lieu + calcul du niveau de risque.
class WeatherInfo {
  final Place place;
  final double temperature;
  final double apparentTemperature;
  final double precipitation; // mm (heure en cours)
  final int weatherCode; // code WMO
  final int cloudCover; // %
  final int humidity; // %
  final double windSpeed; // km/h
  final double windGusts; // km/h
  final int rainProbability; // % (max de la journée)
  final double tempMax;
  final double tempMin;

  // Calculés dans le constructeur
  late final int riskScore;
  late final RiskLevel riskLevel;
  late final List<String> reasons;

  WeatherInfo({
    required this.place,
    required this.temperature,
    required this.apparentTemperature,
    required this.precipitation,
    required this.weatherCode,
    required this.cloudCover,
    required this.humidity,
    required this.windSpeed,
    required this.windGusts,
    required this.rainProbability,
    required this.tempMax,
    required this.tempMin,
  }) {
    _computeRisk();
  }

  /// Lit un objet JSON renvoyé par Open-Meteo.
  factory WeatherInfo.fromJson(Place place, Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    double d(dynamic v) => (v as num?)?.toDouble() ?? 0;
    int i(dynamic v) => (v as num?)?.round() ?? 0;
    dynamic first(String key) {
      final list = daily[key] as List?;
      return (list == null || list.isEmpty) ? null : list.first;
    }

    return WeatherInfo(
      place: place,
      temperature: d(current['temperature_2m']),
      apparentTemperature: d(current['apparent_temperature']),
      precipitation: d(current['precipitation']),
      weatherCode: i(current['weather_code']),
      cloudCover: i(current['cloud_cover']),
      humidity: i(current['relative_humidity_2m']),
      windSpeed: d(current['wind_speed_10m']),
      windGusts: d(current['wind_gusts_10m']),
      rainProbability: i(first('precipitation_probability_max')),
      tempMax: d(first('temperature_2m_max')),
      tempMin: d(first('temperature_2m_min')),
    );
  }

  bool get isStorm => weatherCode >= 95;
  bool get isSnow => (weatherCode >= 71 && weatherCode <= 77) || weatherCode == 85 || weatherCode == 86;
  bool get isFog => weatherCode == 45 || weatherCode == 48;
  bool get isHeavyRain => [65, 67, 82].contains(weatherCode) || precipitation >= 4;
  bool get isRain =>
      (weatherCode >= 51 && weatherCode <= 67) ||
      (weatherCode >= 80 && weatherCode <= 82) ||
      precipitation > 0.2;
  bool get isFreezing => [56, 57, 66, 67].contains(weatherCode) || temperature <= 1;

  /// Calcule un score : plus il est haut, plus c'est risqué de sortir.
  void _computeRisk() {
    int score = 0;
    final r = <String>[];

    if (isStorm) {
      score += 4;
      r.add('⛈️ Orage');
    }
    if (isSnow) {
      score += 3;
      r.add('❄️ Neige');
    }
    if (isHeavyRain) {
      score += 3;
      r.add('🌧️ Fortes pluies');
    } else if (isRain) {
      score += 2;
      r.add('🌦️ Pluie');
    }
    if (isFreezing && !isSnow) {
      score += 2;
      r.add('🧊 Risque de verglas');
    }
    if (isFog) {
      score += 2;
      r.add('🌫️ Brouillard (visibilité réduite)');
    }
    if (windGusts >= 70) {
      score += 3;
      r.add('💨 Rafales très fortes (${windGusts.round()} km/h)');
    } else if (windGusts >= 50) {
      score += 2;
      r.add('💨 Rafales fortes (${windGusts.round()} km/h)');
    }
    if (!isRain && rainProbability >= 70) {
      score += 1;
      r.add('☔ Pluie probable aujourd\'hui ($rainProbability %)');
    }
    if (cloudCover >= 85 && !isRain && !isStorm) {
      score += 1;
      r.add('☁️ Ciel très nuageux');
    }
    if (temperature >= 33) {
      score += 2;
      r.add('🥵 Forte chaleur');
    }

    riskScore = score;
    riskLevel = score >= 4
        ? RiskLevel.eleve
        : score >= 2
            ? RiskLevel.modere
            : RiskLevel.faible;
    reasons = r.isEmpty ? ['✅ Aucun risque particulier'] : r;
  }
}
