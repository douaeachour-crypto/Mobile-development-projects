# 🎬 Movies App — Flutter (Dart)

Cette application Flutter commence par un écran d'**authentification**. Elle affiche ensuite une liste de **films populaires** récupérés depuis l'API **TMDB**. Les films se chargent au fur et à mesure du défilement (**chargement infini**), et l'utilisateur peut garder ses films préférés dans une page **Favoris**.

## 🎥 Démo vidéo

<!-- Glisse ta vidéo .mp4 ici en éditant ce fichier sur GitHub : le lien s'ajoute tout seul -->

---

## ✨ Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| 🔐 Authentification | Formulaire email + mot de passe avec validation, et un compte de test |
| 🎞️ Liste des films | Grille responsive de films populaires (API TMDB) |
| ♾️ Chargement infini | La page suivante (20 films) se charge quand on arrive en bas de la liste |
| 🔍 Recherche | Recherche de films par titre, elle aussi avec chargement infini |
| ❤️ Favoris | Un cœur sur chaque carte : il devient rouge et ajoute le film aux favoris |
| 📄 Détails | Page détail avec image, note, date de sortie et synopsis |
| ☰ Drawer | Menu latéral avec l'email de l'utilisateur, Favoris et Déconnexion |

**Compte de test :** `admin@gmail.com` / `123456`

---

## 📸 Captures d'écran

### 1. Page de connexion
![Login](screenshots/1-login.png)

### 2. Erreur de connexion (mauvais identifiants)
![Erreur login](screenshots/2-login-erreur.png)

### 3. Liste des films
![Films](screenshots/3-films.png)

### 4. Chargement infini (nouvelle page en bas de la liste)
![Chargement infini](screenshots/4-chargement.png)

### 5. Ajout aux favoris (le cœur devient rouge)
![Coeur rouge](screenshots/5-coeur-rouge.png)

### 6. Page Mes favoris
![Favoris](screenshots/6-favoris.png)

### 7. Recherche
![Recherche](screenshots/7-recherche.png)

### 8. Détails d'un film
![Détails](screenshots/8-details.png)

### 9. Drawer (menu latéral)
![Drawer](screenshots/9-drawer.png)

---

## 🗂️ Structure du projet

```
lib/
├── main.dart                      # Point d'entrée, thème, ouvre LoginPage
├── models/
│   └── movie.dart                 # Modèle Movie + fromJson
├── services/
│   ├── movie_api.dart             # Appels HTTP à l'API TMDB (popular + search)
│   └── favorites_manager.dart     # Liste des favoris (ChangeNotifier, singleton)
├── widgets/
│   └── movie_card.dart            # Carte d'un film avec le bouton cœur
└── pages/
    ├── login_page.dart            # Authentification
    ├── movies_page.dart           # Grille + chargement infini + recherche + drawer
    ├── favorites_page.dart        # Films favoris
    └── movie_detail_page.dart     # Détails d'un film
```

## ⚙️ Comment ça marche

- **Chargement infini :** un `ScrollController` surveille le défilement. Quand on arrive près du bas, `_loadMovies()` demande la page suivante (`_currentPage++`) puis ajoute les nouveaux films avec `_movies.addAll(...)`. Le booléen `_isLoading` empêche de lancer deux requêtes en même temps.
- **Favoris :** `FavoritesManager` est un `ChangeNotifier`. Quand on clique sur un cœur, `toggle()` appelle `notifyListeners()`. Tous les `ListenableBuilder` qui écoutent se reconstruisent : le cœur de la carte, le compteur dans l'AppBar et la page Favoris.
- **Grille responsive :** `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 180)` limite la largeur des cartes. Le nombre de colonnes s'adapte donc à l'écran.

## ▶️ Lancer le projet

```bash
flutter pub get
flutter run -d chrome     # ou un émulateur Android
```

## 🛠️ Technologies

Flutter · Dart · package `http` · API [TMDB](https://www.themoviedb.org/)
