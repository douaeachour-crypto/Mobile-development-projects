/// Un lieu (ville) avec ses coordonnées.
class Place {
  final String name;
  final double latitude;
  final double longitude;
  final String region;
  final bool isUserCity; // true pour la ville de l'utilisateur

  const Place({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region = '',
    this.isUserCity = false,
  });
}

/// Grandes villes de France affichées sur la carte et dans la liste.
const List<Place> frenchCities = [
  Place(name: 'Paris', latitude: 48.8566, longitude: 2.3522, region: 'Île-de-France'),
  Place(name: 'Lille', latitude: 50.6292, longitude: 3.0573, region: 'Hauts-de-France'),
  Place(name: 'Strasbourg', latitude: 48.5734, longitude: 7.7521, region: 'Grand Est'),
  Place(name: 'Rennes', latitude: 48.1173, longitude: -1.6778, region: 'Bretagne'),
  Place(name: 'Brest', latitude: 48.3904, longitude: -4.4861, region: 'Bretagne'),
  Place(name: 'Caen', latitude: 49.1829, longitude: -0.3707, region: 'Normandie'),
  Place(name: 'Nantes', latitude: 47.2184, longitude: -1.5536, region: 'Pays de la Loire'),
  Place(name: 'Tours', latitude: 47.3941, longitude: 0.6848, region: 'Centre-Val de Loire'),
  Place(name: 'Dijon', latitude: 47.3220, longitude: 5.0415, region: 'Bourgogne-Franche-Comté'),
  Place(name: 'Lyon', latitude: 45.7640, longitude: 4.8357, region: 'Auvergne-Rhône-Alpes'),
  Place(name: 'Grenoble', latitude: 45.1885, longitude: 5.7245, region: 'Auvergne-Rhône-Alpes'),
  Place(name: 'Clermont-Ferrand', latitude: 45.7772, longitude: 3.0870, region: 'Auvergne-Rhône-Alpes'),
  Place(name: 'Bordeaux', latitude: 44.8378, longitude: -0.5792, region: 'Nouvelle-Aquitaine'),
  Place(name: 'Toulouse', latitude: 43.6047, longitude: 1.4442, region: 'Occitanie'),
  Place(name: 'Montpellier', latitude: 43.6108, longitude: 3.8767, region: 'Occitanie'),
  Place(name: 'Marseille', latitude: 43.2965, longitude: 5.3698, region: "Provence-Alpes-Côte d'Azur"),
  Place(name: 'Nice', latitude: 43.7102, longitude: 7.2620, region: "Provence-Alpes-Côte d'Azur"),
  Place(name: 'Ajaccio', latitude: 41.9192, longitude: 8.7386, region: 'Corse'),
];
