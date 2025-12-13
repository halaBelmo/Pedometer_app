import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pedo_metreapp/models/user_profile.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Singleton setup
  AuthService._privateConstructor();
  static final AuthService _instance = AuthService._privateConstructor();

  factory AuthService() {
    return _instance;
  }

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;
  String? get currentUserId => _firebaseAuth.currentUser?.uid;
  bool get isLoggedIn => _firebaseAuth.currentUser != null;

  // Auth state stream
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // ==================== AUTHENTICATION ====================

  /// Register a new user with email and password
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(name);

      // Create user profile in Firestore
      await _createUserProfile(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Error signing out: $e');
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Update email
  Future<void> updateEmail(String newEmail) async {
    try {
      await currentUser?.updateEmail(newEmail);
      await currentUser?.reload();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      await currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ==================== USER PROFILE MANAGEMENT ====================

  /// Create user profile in Firestore
  Future<void> _createUserProfile({
    required String uid,
    required String email,
    required String name,
  }) async {
    try {
      final userProfile = UserProfile.defaultProfile().copyWith(name: name);

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'name': name,
        'age': userProfile.age,
        'weight': userProfile.weight,
        'height': userProfile.height,
        'strideLength': userProfile.strideLength,
        'dailyGoalSteps': userProfile.dailyGoalSteps,
        'activityLevel': userProfile.activityLevel,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error creating user profile: $e');
    }
  }

  /// Get user profile from Firestore
  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;

      return UserProfile(
        name: data['name'] ?? 'User',
        age: data['age'] ?? 30,
        weight: (data['weight'] ?? 70).toDouble(),
        height: (data['height'] ?? 170).toDouble(),
        strideLength: (data['strideLength'] ?? 0.762).toDouble(),
        dailyGoalSteps: data['dailyGoalSteps'] ?? 10000,
        activityLevel: data['activityLevel'] ?? 'Moderate',
      );
    } catch (e) {
      throw Exception('Error fetching user profile: $e');
    }
  }

  /// Update user profile
  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      await _firestore.collection('users').doc(currentUserId).update({
        'name': profile.name,
        'age': profile.age,
        'weight': profile.weight,
        'height': profile.height,
        'strideLength': profile.strideLength,
        'dailyGoalSteps': profile.dailyGoalSteps,
        'activityLevel': profile.activityLevel,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error updating user profile: $e');
    }
  }

  /// Update specific user metric
  Future<void> updateUserMetric({
    double? weight,
    double? strideLength,
    int? dailyGoalSteps,
    String? activityLevel,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (weight != null) updates['weight'] = weight;
      if (strideLength != null) updates['strideLength'] = strideLength;
      if (dailyGoalSteps != null) updates['dailyGoalSteps'] = dailyGoalSteps;
      if (activityLevel != null) updates['activityLevel'] = activityLevel;

      await _firestore.collection('users').doc(currentUserId).update(updates);
    } catch (e) {
      throw Exception('Error updating user metric: $e');
    }
  }

  /// Delete user account and profile
  Future<void> deleteAccount() async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      // Delete Firestore profile
      await _firestore.collection('users').doc(currentUserId).delete();

      // Delete Firebase Auth user
      await currentUser?.delete();
    } catch (e) {
      throw Exception('Error deleting account: $e');
    }
  }

  // ==================== STEP DATA STORAGE ====================

  /// Save daily step data
  Future<void> saveDailyStepData({
    required int steps,
    required double distance,
    required double calories,
    required int duration,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      final today = DateTime.now();
      final dateString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('dailyStats')
          .doc(dateString)
          .set({
        'date': dateString,
        'steps': steps,
        'distance': distance,
        'calories': calories,
        'duration': duration,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error saving step data: $e');
    }
  }

  /// Get daily step data for specific date
  Future<Map<String, dynamic>?> getDailyStepData(DateTime date) async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      final doc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('dailyStats')
          .doc(dateString)
          .get();

      return doc.data();
    } catch (e) {
      throw Exception('Error fetching daily step data: $e');
    }
  }

  /// Get monthly step data
  Future<List<Map<String, dynamic>>> getMonthlyStepData(int year, int month) async {
    try {
      if (currentUserId == null) {
        throw Exception('No user logged in');
      }

      final startDate = '${year}-${month.toString().padLeft(2, '0')}-01';
      final endDate = '${year}-${month.toString().padLeft(2, '0')}-31';

      final query = await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('dailyStats')
          .where('date', isGreaterThanOrEqualTo: startDate)
          .where('date', isLessThanOrEqualTo: endDate)
          .orderBy('date')
          .get();

      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('Error fetching monthly step data: $e');
    }
  }

  // ==================== HELPER METHODS ====================

  /// Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'operation-not-allowed':
        return 'Email & password accounts are not enabled.';
      case 'user-disabled':
        return 'The user account has been disabled.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }

  /// Verify email
  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } catch (e) {
      throw Exception('Error sending email verification: $e');
    }
  }

  /// Check if email is verified
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  /// Reload user data
  Future<void> reloadUser() async {
    try {
      await currentUser?.reload();
    } catch (e) {
      throw Exception('Error reloading user: $e');
    }
  }
}
