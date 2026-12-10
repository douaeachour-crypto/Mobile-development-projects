# 🌦️ Météo Risque - Flutter (Dart)

Cette application Flutter affiche la météo en **France** grâce à l'API gratuite **[Open-Meteo](https://open-meteo.com/)** (sans clé API). Elle indique les **zones où il est risqué de sortir** (pluie, orage, neige, brouillard, vent fort, ciel très nuageux…).
À la **première utilisation**, l'application pose quelques questions : **ville, quartier, logement et activités habituelles**. Elle s'en sert pour donner des **conseils personnalisés**.

## Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| 📝 Questionnaire de 1re utilisation | Prénom, ville, quartier, type de logement + étage, activités habituelles |
| 💾 Profil sauvegardé | Le profil est enregistré avec `shared_preferences` : le questionnaire ne s'affiche qu'une fois |
| 🏠 Ma ville | Météo actuelle, niveau de risque, raisons du risque, **conseils adaptés aux activités et au logement** |
| 🗺️ Carte | Carte de France (OpenStreetMap) avec un marqueur **vert / orange / rouge** par ville |
| ⚠️ Zones à risque | Liste des villes triées de la plus risquée à la moins risquée, avec un filtre |
| ✏️ Modifier le profil | Depuis l'icône en haut à droite |

### Calcul du risque

| Condition | Points |
|---|---|
| ⛈️ Orage | +4 |
| ❄️ Neige · 🌧️ Fortes pluies · 💨 Rafales ≥ 70 km/h | +3 |
| 🌦️ Pluie · 🧊 Verglas · 🌫️ Brouillard · 💨 Rafales ≥ 50 km/h · 🥵 Chaleur ≥ 33 °C | +2 |
| ☔ Pluie probable (≥ 70 %) · ☁️ Ciel très nuageux (≥ 85 %) | +1 |

**0–1 point** = 🟢 risque faible · **2–3 points** = 🟠 risque modéré · **4 points et plus** = 🔴 risque élevé

---

## 📸 Captures d'écran

### 1. Questionnaire de première utilisation
<img width="800" height="618" alt="1-questionnaire" src="https://github.com/user-attachments/assets/8f40800b-4479-4608-8e2a-8fee675d719d" />


### 2. Ma ville : météo, risque et conseils personnalisés
<img width="800" height="600" alt="2-ma-ville" src="https://github.com/user-attachments/assets/3f49100c-87a5-4613-9f69-b85b6855c10f" />


### 3. Carte des zones à risque
<img width="800" height="600" alt="3-carte" src="https://github.com/user-attachments/assets/1fe03130-a337-440c-82f6-841913067152" />


### 4. Liste des zones à risque
<img width="800" height="600" alt="4-zones-a-risque" src="https://github.com/user-attachments/assets/ee50489c-7e9d-452c-af7e-e8593873b651" />


---

## Structure du projet

```
lib/
├── main.dart                     # Profil existant ? -> Accueil, sinon -> Questionnaire
├── models/
│   ├── user_profile.dart         # Profil (ville, quartier, logement, activités)
│   ├── place.dart                # Lieu + liste des grandes villes de France
│   └── weather_info.dart         # Météo d'un lieu + calcul du risque
├── services/
│   ├── weather_service.dart      # API Open-Meteo (géocodage + météo)
│   └── profile_storage.dart      # Sauvegarde du profil (shared_preferences)
├── utils/
│   ├── weather_ui.dart           # Descriptions, icônes et couleurs du risque
│   └── advice.dart               # Conseils personnalisés
├── widgets/
│   └── city_weather_sheet.dart   # Détail d'une ville (bottom sheet)
└── pages/
    ├── onboarding_page.dart      # Questionnaire
    ├── home_page.dart            # Accueil + barre de navigation
    ├── my_city_tab.dart          # Onglet « Ma ville »
    ├── map_tab.dart              # Onglet « Carte »
    └── risk_list_tab.dart        # Onglet « Zones à risque »
```

## ⚙️ Comment ça marche

- **Première utilisation :** `main.dart` lit le profil dans `shared_preferences`. S'il n'y en a pas, l'application affiche `OnboardingPage`.
- **Géocodage :** la ville saisie est convertie en coordonnées (latitude / longitude) avec l'API de géocodage d'Open-Meteo.
- **Une seule requête :** Open-Meteo accepte plusieurs coordonnées séparées par des virgules. La météo de toutes les villes arrive donc en un seul appel HTTP.
- **Risque :** `WeatherInfo` additionne des points selon le code météo WMO, les précipitations, les rafales, la couverture nuageuse et la température.
- **Conseils :** `buildAdvice()` croise la météo avec les activités (vélo, voiture, marche…) et le logement (maison, étage, rez-de-chaussée).

## Lancer le projet

```bash
flutter pub get
flutter run -d chrome
```

## Technologies

Flutter · Dart · `http` · `shared_preferences` · `flutter_map` + `latlong2` · API Open-Meteo · OpenStreetMap
