import 'package:flutter/material.dart';
import '../models/place.dart';
import '../models/user_profile.dart';
import '../models/weather_info.dart';
import '../services/weather_service.dart';
import 'map_tab.dart';
import 'my_city_tab.dart';
import 'onboarding_page.dart';
import 'risk_list_tab.dart';

class HomePage extends StatefulWidget {
  final UserProfile profile;
  const HomePage({super.key, required this.profile});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = WeatherService();
  int _tab = 0;
  bool _loading = true;
  String? _error;
  WeatherInfo? _myWeather; // météo de la ville de l'utilisateur
  List<WeatherInfo> _cities = []; // météo des villes de France

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final p = widget.profile;
    final myPlace = Place(
      name: p.city,
      latitude: p.latitude,
      longitude: p.longitude,
      region: p.country,
      isUserCity: true,
    );
    // Ma ville en premier, puis les villes de France (sans doublon)
    final places = [
      myPlace,
      ...frenchCities.where((c) => c.name.toLowerCase() != p.city.toLowerCase()),
    ];

    try {
      final results = await _service.fetchWeather(places);
      if (!mounted) return;
      setState(() {
        _myWeather = results.first;
        _cities = results;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _editProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OnboardingPage(existing: widget.profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour ${widget.profile.name} 👋'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
          IconButton(
            tooltip: 'Modifier mon profil',
            icon: const Icon(Icons.manage_accounts),
            onPressed: _editProfile,
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Ma ville'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Carte'),
          NavigationDestination(icon: Icon(Icons.warning_amber_outlined), selectedIcon: Icon(Icons.warning), label: 'Zones à risque'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _myWeather == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _myWeather == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
              const SizedBox(height: 12),
              Text('Impossible de charger la météo\n$_error', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }

    return switch (_tab) {
      0 => MyCityTab(profile: widget.profile, weather: _myWeather!, onRefresh: _load),
      1 => MapTab(cities: _cities),
      _ => RiskListTab(cities: _cities),
    };
  }
}
