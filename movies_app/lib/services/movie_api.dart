import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';

/// Service qui communique avec l'API TMDB.
class MovieApi {
  static const String _apiKey = 'ed32d5a495628ab25154a445e0d537bf';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  /// Récupère UNE page de films populaires (20 films par page).
  /// [page] commence à 1 ; on l'incrémente pour charger la suite.
  Future<List<Movie>> fetchPopularMovies(int page) async {
    final url = Uri.parse(
      '$_baseUrl/movie/popular?api_key=$_apiKey&language=fr-FR&page=$page',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception(
        'Erreur ${response.statusCode} lors du chargement des films',
      );
    }
  }

  /// Recherche des films par titre.
  Future<List<Movie>> searchMovies(String query, int page) async {
    final url = Uri.parse(
      '$_baseUrl/search/movie?api_key=$_apiKey&language=fr-FR'
      '&query=${Uri.encodeQueryComponent(query)}&page=$page',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];
      return results.map((json) => Movie.fromJson(json)).toList();
    } else {
      throw Exception('Erreur ${response.statusCode} lors de la recherche');
    }
  }
}
