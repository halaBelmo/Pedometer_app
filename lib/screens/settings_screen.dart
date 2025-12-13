import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pedo_metreapp/models/user_profile.dart';
import 'package:pedo_metreapp/services/database_service.dart';
import 'package:pedo_metreapp/services/stats_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late UserProfile _profile;
  bool _loading = false;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _strideController = TextEditingController();
  final _goalController = TextEditingController();
  String _activityLevel = 'Moderate';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    // Try to fetch profile from Firestore via DatabaseService,
    // fallback to StatsService's current profile.
    final dbProfile = await DatabaseService().getUserProfile();
    final serviceProfile = StatsService().userProfile;
    setState(() {
      _profile = dbProfile ?? serviceProfile;
      _nameController.text = _profile.name;
      _ageController.text = _profile.age.toString();
      _weightController.text = _profile.weight.toStringAsFixed(1);
      _heightController.text = _profile.height.toStringAsFixed(1);
      _strideController.text = _profile.strideLength.toStringAsFixed(3);
      _goalController.text = _profile.dailyGoalSteps.toString();
      _activityLevel = _profile.activityLevel;
      _loading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = UserProfile(
      name: _nameController.text,
      age: int.tryParse(_ageController.text) ?? _profile.age,
      weight: double.tryParse(_weightController.text) ?? _profile.weight,
      height: double.tryParse(_heightController.text) ?? _profile.height,
      strideLength: double.tryParse(_strideController.text) ?? _profile.strideLength,
      dailyGoalSteps: int.tryParse(_goalController.text) ?? _profile.dailyGoalSteps,
      activityLevel: _activityLevel,
    );

    // Save to database and also update in-memory StatsService.
    await DatabaseService().saveUserProfile(updated);
    StatsService().updateUserProfile(updated);

    if (!mounted) return;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving profile: $e')),
      );
    }

  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Height (cm)'),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _strideController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Stride length (m)'),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              TextFormField(
                controller: _goalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Daily goal steps'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _activityLevel,
                decoration: const InputDecoration(labelText: 'Activity level'),
                items: <String>['Sedentary', 'Light', 'Moderate', 'Active', 'Very active']
                    .map((level) => DropdownMenuItem(value: level, child: Text(level)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _activityLevel = v);
                },
              ),
              const SizedBox(height: 16),
              Row(children: [
                ElevatedButton(
                  onPressed: _saveProfile,
                  child: const Text('Save'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Logout'),
                ),
              ])
            ],
          ),
        ),
      ),
    );
  }
}
