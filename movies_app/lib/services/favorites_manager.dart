import 'package:flutter/foundation.dart';
import '../models/movie.dart';

/// Gère la liste des films favoris, partagée par toutes les pages.
/// ChangeNotifier : quand la liste change, on appelle notifyListeners()
/// et tous les widgets qui écoutent se reconstruisent (cœur rouge, page Favoris...).
class FavoritesManager extends ChangeNotifier {
  // Singleton : une seule instance pour toute l'application
  FavoritesManager._();
  static final FavoritesManager instance = FavoritesManager._();

  final List<Movie> _favorites = [];

  List<Movie> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(Movie movie) => _favorites.any((m) => m.id == movie.id);

  /// Ajoute le film s'il n'est pas favori, sinon le retire.
  void toggle(Movie movie) {
    if (isFavorite(movie)) {
      _favorites.removeWhere((m) => m.id == movie.id);
    } else {
      _favorites.add(movie);
    }
    notifyListeners();
  }
}
