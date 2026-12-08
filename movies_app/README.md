[README.md](https://github.com/user-attachments/files/36067841/README.md)
# 🎬 Movies App — Flutter (Dart)

Cette application Flutter commence par un écran d'**authentification**. Elle affiche ensuite une liste de **films populaires** récupérés depuis l'API **TMDB**. Les films se chargent au fur et à mesure du défilement (**chargement infini**), et l'utilisateur peut garder ses films préférés dans une page **Favoris**.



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
<img width="959" height="503" alt="login" src="https://github.com/user-attachments/assets/556603f4-93d6-484f-b15a-ba5f1812951a" />


### 2. Erreur de connexion (mauvais identifiants)
<img width="959" height="503" alt="error" src="https://github.com/user-attachments/assets/2f616b9c-df02-4a52-9feb-01f6396789d4" />


### 3. Liste des films
<img width="959" height="503" alt="liste" src="https://github.com/user-attachments/assets/fc28aba5-77e2-4079-a82c-f1dd24854a04" />


### 4. Chargement infini (nouvelle page en bas de la liste)
<img width="959" height="503" alt="chargemenent" src="https://github.com/user-attachments/assets/5913c556-2a86-4e25-bc3f-92b19aac5337" />


### 5. Ajout aux favoris (le cœur devient rouge)
<img width="959" height="506" alt="add" src="https://github.com/user-attachments/assets/02301bb0-93d1-4fbd-9942-df3053ff60a9" />


### 6. Page Mes favoris
<img width="958" height="503" alt="favs" src="https://github.com/user-attachments/assets/d3e43b67-6834-493b-939a-3aa0d6ba63d1" />


### 7. Recherche
<img width="959" height="506" alt="recherche" src="https://github.com/user-attachments/assets/1eadee01-f7ea-4e6c-9003-ae7319cbd1dd" />


### 8. Détails d'un film
<img width="959" height="503" alt="detail" src="https://github.com/user-attachments/assets/ff539e55-277b-4370-9199-6a36b04a5588" />


### 9. Drawer (menu latéral)
<img width="959" height="506" alt="drawer" src="https://github.com/user-attachments/assets/910353f3-2e10-4803-a623-b288ea2b28bd" />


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
