/// Informations demandées à la première utilisation.
class UserProfile {
  final String name;
  final String city;
  final String neighborhood;
  final String housingType; // Appartement, Maison, ...
  final int floor; // étage (0 = rez-de-chaussée)
  final List<String> activities;
  // Coordonnées de la ville (trouvées avec l'API de géocodage)
  final double latitude;
  final double longitude;
  final String country;

  const UserProfile({
    required this.name,
    required this.city,
    required this.neighborhood,
    required this.housingType,
    required this.floor,
    required this.activities,
    required this.latitude,
    required this.longitude,
    required this.country,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'city': city,
        'neighborhood': neighborhood,
        'housingType': housingType,
        'floor': floor,
        'activities': activities,
        'latitude': latitude,
        'longitude': longitude,
        'country': country,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] ?? '',
        city: json['city'] ?? '',
        neighborhood: json['neighborhood'] ?? '',
        housingType: json['housingType'] ?? 'Appartement',
        floor: json['floor'] ?? 0,
        activities: List<String>.from(json['activities'] ?? []),
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        country: json['country'] ?? '',
      );
}

/// Choix proposés dans le questionnaire
const List<String> housingTypes = [
  'Appartement',
  'Maison',
  'Studio / chambre',
  'Résidence étudiante',
];

const List<String> allActivities = [
  'Marche à pied',
  'Vélo / trottinette',
  'Course / sport en extérieur',
  'Transports en commun',
  'Voiture',
  'Travail en extérieur',
  'Études (fac / école)',
  'Courses / marché',
  'Sorties avec enfants',
  'Promener le chien',
];
