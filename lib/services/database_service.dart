import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pedo_metreapp/models/step_data.dart';
import 'package:pedo_metreapp/models/user_profile.dart';

class DatabaseService {
  DatabaseService._privateConstructor();

  static final DatabaseService _instance = DatabaseService._privateConstructor();
  factory DatabaseService() => _instance;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Save a StepData object to Firestore under users/{uid}/steps
  Future<void> saveStepData(StepData stepData) async {
    final uid = _uid;
    if (uid == null) return; // Not signed in

    final doc = _db.collection('users').doc(uid).collection('steps').doc();
    await doc.set({
      'steps': stepData.steps,
      'timestamp': Timestamp.fromDate(stepData.timestamp.toUtc()),
    });
  }

  // Get the step history for the current user
  Future<List<StepData>> getStepHistory() async {
    final uid = _uid;
    if (uid == null) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('steps')
        .orderBy('timestamp', descending: false)
        .get();

    return snapshot.docs.map((d) {
      final data = d.data();
      final timestamp = (data['timestamp'] as Timestamp).toDate();
      return StepData(steps: data['steps'] as int, timestamp: timestamp);
    }).toList();
  }

  // Save a snapshot of user state (e.g., connection status, device name, scanning state)
  Future<void> saveUserState(Map<String, dynamic> state) async {
    final uid = _uid;
    if (uid == null) return; // Not signed in
    final doc = _db.collection('users').doc(uid).collection('states').doc();
    final dataWithTs = Map<String, dynamic>.from(state);
    dataWithTs['timestamp'] = Timestamp.fromDate(DateTime.now().toUtc());
    await doc.set(dataWithTs);
  }

  // Save user profile data to Firestore under users/{uid}/profile
  Future<void> saveUserProfile(UserProfile profile) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set({
      'name': profile.name,
      'age': profile.age,
      'weight': profile.weight,
      'height': profile.height,
      'strideLength': profile.strideLength,
      'dailyGoalSteps': profile.dailyGoalSteps,
      'activityLevel': profile.activityLevel,
    }, SetOptions(merge: true));
  }

  // Load user profile for current user (if exists)
  Future<UserProfile?> getUserProfile() async {
    final uid = _uid;
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return UserProfile(
      name: data['name'] ?? 'User',
      age: data['age'] ?? 30,
      weight: (data['weight'] as num?)?.toDouble() ?? 70.0,
      height: (data['height'] as num?)?.toDouble() ?? 170.0,
      strideLength: (data['strideLength'] as num?)?.toDouble() ?? 0.762,
      dailyGoalSteps: data['dailyGoalSteps'] ?? 10000,
      activityLevel: data['activityLevel'] ?? 'Moderate',
    );
  }
}
