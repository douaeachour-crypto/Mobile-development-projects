import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/favorites_manager.dart';
import '../services/movie_api.dart';
import '../widgets/movie_card.dart';
import 'favorites_page.dart';
import 'login_page.dart';

class MoviesPage extends StatefulWidget {
  final String userEmail;
  const MoviesPage({super.key, required this.userEmail});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  final MovieApi _api = MovieApi();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<Movie> _movies = []; // tous les films déjà chargés
  int _currentPage = 1; // prochaine page à demander
  bool _isLoading = false; // évite de lancer 2 requêtes en même temps
  bool _hasMore = true; // false quand l'API n'a plus de résultats
  String? _error;
  String _query = ''; // vide = films populaires, sinon recherche

  @override
  void initState() {
    super.initState();
    _loadMovies(); // charge la page 1

    // Chargement infini : quand on arrive près du bas, on charge la page suivante
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        _loadMovies();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMovies() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final newMovies = _query.isEmpty
          ? await _api.fetchPopularMovies(_currentPage)
          : await _api.searchMovies(_query, _currentPage);

      setState(() {
        _movies.addAll(newMovies); // on AJOUTE à la liste existante
        _currentPage++;
        if (newMovies.isEmpty) _hasMore = false;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }

    // Sur un grand écran, la 1ère page peut ne pas remplir l'écran :
    // il n'y a alors pas de scroll, donc on charge la page suivante directement.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _error == null &&
          _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent == 0) {
        _loadMovies();
      }
    });
  }

  /// Remet tout à zéro (rafraîchissement ou nouvelle recherche).
  Future<void> _reset({String query = ''}) async {
    setState(() {
      _query = query;
      _movies.clear();
      _currentPage = 1;
      _hasMore = true;
    });
    await _loadMovies();
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FavoritesPage()),
    );
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesManager.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Films'),
        actions: [
          // Cœur avec le nombre de favoris
          ListenableBuilder(
            listenable: favs,
            builder: (context, _) => IconButton(
              tooltip: 'Mes favoris',
              onPressed: _openFavorites,
              icon: Badge(
                isLabelVisible: favs.favorites.isNotEmpty,
                label: Text('${favs.favorites.length}'),
                child: const Icon(Icons.favorite, color: Colors.red),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text('Utilisateur'),
              accountEmail: Text(widget.userEmail),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.local_movies),
              title: const Text('Films populaires'),
              onTap: () {
                Navigator.pop(context);
                _searchController.clear();
                _reset();
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite, color: Colors.red),
              title: const Text('Mes favoris'),
              onTap: () {
                Navigator.pop(context);
                _openFavorites();
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Déconnexion'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher un film...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _reset();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onSubmitted: (value) => _reset(query: value.trim()),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    // Erreur au tout premier chargement
    if (_movies.isEmpty && _error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: () => _reset(query: _query),
                child: const Text('Réessayer')),
          ],
        ),
      );
    }

    // Premier chargement en cours
    if (_movies.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_movies.isEmpty) {
      return const Center(child: Text('Aucun film trouvé'));
    }

    return RefreshIndicator(
      onRefresh: () => _reset(query: _query),
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(10),
        gridDelegate: movieGridDelegate, // cartes de 180 px max
        // +1 case en bas pour afficher le loader pendant le chargement de la page suivante
        itemCount: _movies.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _movies.length) {
            return const Center(child: CircularProgressIndicator());
          }
          return MovieCard(movie: _movies[index]);
        },
      ),
    );
  }
}
