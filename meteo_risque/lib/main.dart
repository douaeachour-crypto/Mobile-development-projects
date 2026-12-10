import 'package:flutter/material.dart';
import 'models/user_profile.dart';
import 'pages/home_page.dart';
import 'pages/onboarding_page.dart';
import 'services/profile_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Premier lancement ? On regarde si un profil est déjà enregistré.
  final UserProfile? profile = await ProfileStorage.load();

  runApp(MeteoApp(profile: profile));
}

class MeteoApp extends StatelessWidget {
  final UserProfile? profile;
  const MeteoApp({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Météo Risque',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      // Pas de profil -> questionnaire de première utilisation
      home: profile == null
          ? const OnboardingPage()
          : HomePage(profile: profile!),
    );
  }
}
