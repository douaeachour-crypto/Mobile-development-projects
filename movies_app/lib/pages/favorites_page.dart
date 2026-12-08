import 'package:flutter/material.dart';
import '../services/favorites_manager.dart';
import '../widgets/movie_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesManager.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: ListenableBuilder(
        listenable: favs, // si on retire un cœur ici, la carte disparaît
        builder: (context, _) {
          final list = favs.favorites;

          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 70, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Aucun film favori pour le moment',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: movieGridDelegate,
            itemCount: list.length,
            itemBuilder: (context, index) => MovieCard(movie: list[index]),
          );
        },
      ),
    );
  }
}
