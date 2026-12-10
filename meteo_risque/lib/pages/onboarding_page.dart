import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/profile_storage.dart';
import '../services/weather_service.dart';
import 'home_page.dart';

/// Questionnaire affiché à la première utilisation (et pour modifier le profil).
class OnboardingPage extends StatefulWidget {
  final UserProfile? existing; // non null = modification du profil
  const OnboardingPage({super.key, this.existing});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _neighborhoodController = TextEditingController();

  String _housingType = housingTypes.first;
  int _floor = 0;
  final Set<String> _activities = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      _nameController.text = p.name;
      _cityController.text = p.city;
      _neighborhoodController.text = p.neighborhood;
      _housingType = p.housingType;
      _floor = p.floor;
      _activities.addAll(p.activities);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _neighborhoodController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_activities.isEmpty) {
      _showError('Choisissez au moins une activité');
      return;
    }

    setState(() => _saving = true);
    try {
      // On cherche les coordonnées de la ville saisie
      final place = await WeatherService().geocode(_cityController.text.trim());
      if (place == null) {
        _showError('Ville introuvable, vérifiez l\'orthographe');
        return;
      }

      final profile = UserProfile(
        name: _nameController.text.trim(),
        city: place.name,
        neighborhood: _neighborhoodController.text.trim(),
        housingType: _housingType,
        floor: _housingType == 'Maison' ? 0 : _floor,
        activities: _activities.toList(),
        latitude: place.latitude,
        longitude: place.longitude,
        country: place.region,
      );
      await ProfileStorage.save(profile);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomePage(profile: profile)),
        (route) => false,
      );
    } catch (e) {
      _showError('Erreur réseau : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Modifier mon profil' : 'Bienvenue 👋'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (!editing) ...[
                  const Icon(Icons.cloud_queue, size: 70, color: Colors.blue),
                  const SizedBox(height: 8),
                  const Text(
                    'Quelques questions pour personnaliser vos alertes météo',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                ],

                // ---------- Identité & lieu ----------
                _sectionTitle('📍 Où habitez-vous ?'),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Prénom',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'Ville (ex : Lyon, Paris, Fès…)',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _neighborhoodController,
                  decoration: const InputDecoration(
                    labelText: 'Quartier',
                    prefixIcon: Icon(Icons.map),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
                ),

                // ---------- Logement ----------
                const SizedBox(height: 24),
                _sectionTitle('🏠 Votre logement'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: housingTypes
                      .map((h) => ChoiceChip(
                            label: Text(h),
                            selected: _housingType == h,
                            onSelected: (_) => setState(() => _housingType = h),
                          ))
                      .toList(),
                ),
                if (_housingType != 'Maison') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Étage :'),
                      Expanded(
                        child: Slider(
                          value: _floor.toDouble(),
                          min: 0,
                          max: 15,
                          divisions: 15,
                          label: _floor == 0 ? 'RDC' : '$_floor',
                          onChanged: (v) => setState(() => _floor = v.round()),
                        ),
                      ),
                      Text(_floor == 0 ? 'Rez-de-chaussée' : '$_floor ème'),
                    ],
                  ),
                ],

                // ---------- Activités ----------
                const SizedBox(height: 24),
                _sectionTitle('🚶 Vos activités habituelles'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allActivities
                      .map((act) => FilterChip(
                            label: Text(act),
                            selected: _activities.contains(act),
                            onSelected: (sel) => setState(() {
                              sel ? _activities.add(act) : _activities.remove(act);
                            }),
                          ))
                      .toList(),
                ),

                const SizedBox(height: 32),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(editing ? 'Enregistrer' : 'Commencer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );
}
