import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../pages/movie_detail_page.dart';
import '../services/favorites_manager.dart';

/// Carte d'un film (utilisée dans la page Films ET la page Favoris).
class MovieCard extends StatelessWidget {
  final Movie movie;
  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesManager.instance;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MovieDetailPage(movie: movie)),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  movie.posterUrl != null
                      ? Image.network(
                          movie.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 40),
                        )
                      : const Icon(Icons.movie, size: 50),

                  // Bouton cœur en haut à droite
                  Positioned(
                    top: 4,
                    right: 4,
                    child: ListenableBuilder(
                      listenable:
                          favs, // se reconstruit quand les favoris changent
                      builder: (context, _) {
                        final isFav = favs.isFavorite(movie);
                        return CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            iconSize: 20,
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.white,
                            ),
                            onPressed: () {
                              favs.toggle(movie);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text(isFav
                                      ? '${movie.title} retiré des favoris'
                                      : '${movie.title} ajouté aux favoris'),
                                ));
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text(movie.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grille commune : la taille des cartes reste petite quelle que soit
/// la largeur de l'écran (mobile ou navigateur). Le nombre de colonnes s'adapte.
const movieGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 180, // largeur max d'une carte en pixels
  childAspectRatio: 0.58,
  crossAxisSpacing: 10,
  mainAxisSpacing: 10,
);
