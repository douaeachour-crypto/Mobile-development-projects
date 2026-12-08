import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/favorites_manager.dart';

class MovieDetailPage extends StatelessWidget {
  final Movie movie;
  const MovieDetailPage({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final image = movie.backdropUrl ?? movie.posterUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        actions: [
          // Même cœur que sur la carte : rouge si le film est en favori
          ListenableBuilder(
            listenable: FavoritesManager.instance,
            builder: (context, _) {
              final isFav = FavoritesManager.instance.isFavorite(movie);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : null,
                ),
                onPressed: () => FavoritesManager.instance.toggle(movie),
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          if (image != null)
            Image.network(image, height: 230, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text('${movie.voteAverage.toStringAsFixed(1)} / 10'),
                    const SizedBox(width: 20),
                    const Icon(Icons.calendar_today, size: 18),
                    const SizedBox(width: 4),
                    Text(movie.releaseDate.isEmpty ? '—' : movie.releaseDate),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Synopsis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  movie.overview.isEmpty
                      ? 'Aucun synopsis disponible.'
                      : movie.overview,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
