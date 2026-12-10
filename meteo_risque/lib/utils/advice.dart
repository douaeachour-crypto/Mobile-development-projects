import '../models/user_profile.dart';
import '../models/weather_info.dart';

/// Conseils personnalisés selon la météo, le logement et les activités.
List<String> buildAdvice(UserProfile p, WeatherInfo w) {
  final advice = <String>[];
  final a = p.activities;
  final wet = w.isRain || w.isHeavyRain || w.isStorm;
  final windy = w.windGusts >= 50;

  // Danger général
  if (w.isStorm) {
    advice.add("⛈️ Orage : restez à l'intérieur si possible, évitez les arbres et les espaces ouverts.");
  }
  if (w.isFreezing) {
    advice.add('🧊 Routes et trottoirs glissants : marchez prudemment.');
  }
  if (w.temperature >= 33) {
    advice.add('🥵 Buvez beaucoup d\'eau et évitez de sortir entre 12h et 16h.');
  }

  // Activités habituelles
  if (a.contains('Vélo / trottinette') && (wet || windy || w.isFreezing)) {
    advice.add('🚲 Évitez le vélo / la trottinette aujourd\'hui (chaussée glissante ou rafales).');
  }
  if (a.contains('Course / sport en extérieur') && (wet || windy || w.temperature >= 30)) {
    advice.add('🏃 Préférez un sport en salle ou décalez votre séance.');
  }
  if (a.contains('Marche à pied') && wet) {
    advice.add('🚶 Prenez un parapluie et des chaussures imperméables.');
  }
  if (a.contains('Voiture') && (w.isHeavyRain || w.isFog || w.isSnow || w.isFreezing)) {
    advice.add('🚗 Visibilité / adhérence réduites : roulez moins vite et gardez vos distances.');
  }
  if (a.contains('Transports en commun') && w.riskLevel == RiskLevel.eleve) {
    advice.add('🚌 Prévoyez des retards dans les transports.');
  }
  if (a.contains('Travail en extérieur') && w.riskLevel != RiskLevel.faible) {
    advice.add('👷 Équipez-vous (imperméable, gants…) et faites des pauses à l\'abri.');
  }
  if (a.contains('Études (fac / école)') && wet) {
    advice.add('🎒 Protégez votre sac et votre ordinateur de la pluie.');
  }
  if (a.contains('Courses / marché') && w.riskLevel != RiskLevel.faible) {
    advice.add('🛒 Faites vos courses pendant une accalmie ou en drive.');
  }
  if (a.contains('Sorties avec enfants') && w.riskLevel != RiskLevel.faible) {
    advice.add('👨‍👧 Privilégiez une activité en intérieur avec les enfants.');
  }
  if (a.contains('Promener le chien') && (wet || windy)) {
    advice.add('🐕 Faites une promenade courte près de chez vous.');
  }

  // Logement
  if (p.housingType == 'Maison' && windy) {
    advice.add('🏡 Rentrez le mobilier de jardin et fermez les volets.');
  }
  if (p.floor == 0 && w.isHeavyRain) {
    advice.add('🏠 Rez-de-chaussée : surveillez les infiltrations d\'eau.');
  }
  if (p.floor >= 3 && windy) {
    advice.add('🏢 Étage élevé : rentrez les objets du balcon.');
  }

  if (advice.isEmpty) {
    advice.add('👍 Conditions favorables pour vos activités habituelles.');
  }
  return advice;
}
