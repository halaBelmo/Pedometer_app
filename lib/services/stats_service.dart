import 'package:pedo_metreapp/models/user_profile.dart';
import 'package:pedo_metreapp/models/stats_data.dart';
import 'package:pedo_metreapp/models/step_data.dart';
import 'package:pedo_metreapp/services/database_service.dart';

class StatsService {
  late UserProfile userProfile;
  final List<StepData> _stepHistory = [];

  // Singleton setup
  StatsService._privateConstructor() {
    userProfile = UserProfile.defaultProfile();
  }

  static final StatsService _instance = StatsService._privateConstructor();

  factory StatsService() {
    return _instance;
  }

  // ==================== DISTANCE CALCULATIONS ====================

  /// Calculate distance traveled in kilometers
  /// stride_length is in meters, steps is count
  double getDistance(int steps, {double? strideLength}) {
    final stride = strideLength ?? userProfile.strideLength;
    return (steps * stride) / 1000; // Convert to km
  }

  /// Calculate distance in miles
  double getDistanceInMiles(int steps, {double? strideLength}) {
    final distanceKm = getDistance(steps, strideLength: strideLength);
    return distanceKm * 0.621371; // Convert km to miles
  }

  // ==================== CALORIES CALCULATIONS ====================

  /// Calculate calories burned using MET (Metabolic Equivalent) formula
  /// MET value for walking = 3.5 (at moderate pace ~1.4 m/s)
  /// Formula: Calories = (MET × weight in kg × duration in hours)
  double getCalories(
    int steps, {
    double? weight,
    double? speed,
    double? strideLength,
  }) {
    final w = weight ?? userProfile.weight;
    final s = speed ?? 1.4; // m/s (moderate walking pace)
    final stride = strideLength ?? userProfile.strideLength;

    // Calculate distance in meters
    final distanceMeters = steps * stride;

    // Calculate time in hours
    final timeInSeconds = distanceMeters / s;
    final timeInHours = timeInSeconds / 3600;

    // MET value varies with activity level
    final metValue = _getMETValue(s);

    // Calories = MET × weight × time
    return metValue * w * timeInHours;
  }

  /// Get MET value based on walking speed
  /// Returns appropriate MET value for energy expenditure calculation
  double _getMETValue(double speedMps) {
    // Convert m/s to km/h for easier reference
    final speedKmh = speedMps * 3.6;

    if (speedKmh < 2.4) return 2.0; // Very slow walking
    if (speedKmh < 3.2) return 2.8; // Slow walking
    if (speedKmh < 4.0) return 3.5; // Moderate walking (standard)
    if (speedKmh < 4.8) return 4.0; // Brisk walking
    if (speedKmh < 5.6) return 5.0; // Very brisk walking
    return 6.0; // Athlete pace
  }

  /// Calculate calories with activity level modifier
  double getCaloriesWithActivityLevel(int steps) {
    double baseCalories = getCalories(steps);
    final multiplier = _getActivityMultiplier(userProfile.activityLevel);
    return baseCalories * multiplier;
  }

  /// Get activity level multiplier for calorie adjustment
  double _getActivityMultiplier(String activityLevel) {
    switch (activityLevel.toLowerCase()) {
      case 'sedentary':
        return 0.8;
      case 'light':
        return 0.9;
      case 'moderate':
        return 1.0;
      case 'active':
        return 1.1;
      case 'very active':
        return 1.2;
      default:
        return 1.0;
    }
  }

  // ==================== TIME/DURATION CALCULATIONS ====================

  /// Calculate duration in minutes for given steps
  /// Assumes moderate walking speed of 1.4 m/s
  int getDuration(int steps, {double? speed, double? strideLength}) {
    final s = speed ?? 1.4; // m/s
    final stride = strideLength ?? userProfile.strideLength;

    // Distance in meters
    final distanceMeters = steps * stride;

    // Time in seconds
    final timeInSeconds = distanceMeters / s;

    // Convert to minutes (rounded)
    return (timeInSeconds / 60).round();
  }

  /// Calculate duration in seconds
  int getDurationInSeconds(int steps, {double? speed, double? strideLength}) {
    final s = speed ?? 1.4;
    final stride = strideLength ?? userProfile.strideLength;
    final distanceMeters = steps * stride;
    return (distanceMeters / s).round();
  }

  // ==================== STEP STATISTICS ====================

  /// Add step data to history (also saves in Firestore when signed in)
  Future<void> addStepData(StepData stepData) async {
    _stepHistory.add(stepData);
    try {
      await DatabaseService().saveStepData(stepData);
    } catch (e) {
      // Fail silently (or log) if saving fails - keep in memory state
    }
  }

  /// Get average steps per hour
  double getAverageStepsPerHour() {
    if (_stepHistory.isEmpty) return 0.0;

    int totalSteps = 0;
    for (var data in _stepHistory) {
      totalSteps += data.steps;
    }

    if (_stepHistory.length < 2) return totalSteps.toDouble();

    final firstTime = _stepHistory.first.timestamp;
    final lastTime = _stepHistory.last.timestamp;
    final durationHours = lastTime.difference(firstTime).inMinutes / 60;

    if (durationHours == 0) return totalSteps.toDouble();
    return totalSteps / durationHours;
  }

  /// Get current step rate (steps per minute)
  double getCurrentStepRate() {
    if (_stepHistory.length < 2) return 0.0;

    final recentData = _stepHistory.sublist(
      (_stepHistory.length - 10).clamp(0, _stepHistory.length),
    );

    if (recentData.length < 2) return 0.0;

    int totalSteps = recentData.last.steps - recentData.first.steps;
    final timeInMinutes =
        recentData.last.timestamp.difference(recentData.first.timestamp).inSeconds / 60;

    if (timeInMinutes == 0) return 0.0;
    return totalSteps / timeInMinutes;
  }

  // ==================== GOAL TRACKING ====================

  /// Calculate progress towards daily goal
  double getGoalProgress(int currentSteps) {
    final goal = userProfile.dailyGoalSteps;
    return (currentSteps / goal).clamp(0.0, 1.0);
  }

  /// Get remaining steps to reach goal
  int getRemainingSteps(int currentSteps) {
    final remaining = userProfile.dailyGoalSteps - currentSteps;
    return remaining > 0 ? remaining : 0;
  }

  /// Check if daily goal is achieved
  bool isDailyGoalAchieved(int currentSteps) {
    return currentSteps >= userProfile.dailyGoalSteps;
  }

  // ==================== PACE CALCULATIONS ====================

  /// Calculate pace in minutes per kilometer
  double getPaceMinutesPerKm(int steps, {int? durationMinutes}) {
    final distanceKm = getDistance(steps);
    if (distanceKm == 0) return 0.0;

    final duration = durationMinutes ?? getDuration(steps);
    return duration / distanceKm;
  }

  /// Calculate pace in minutes per mile
  double getPaceMinutesPerMile(int steps, {int? durationMinutes}) {
    final distanceMiles = getDistanceInMiles(steps);
    if (distanceMiles == 0) return 0.0;

    final duration = durationMinutes ?? getDuration(steps);
    return duration / distanceMiles;
  }

  /// Get human-readable pace format (MM:SS per km)
  String getPaceFormatted(int steps, {int? durationMinutes}) {
    final paceMinutes = getPaceMinutesPerKm(steps, durationMinutes: durationMinutes);
    final minutes = paceMinutes.toInt();
    final seconds = ((paceMinutes - minutes) * 60).toInt();
    return '$minutes:${seconds.toString().padLeft(2, '0')}/km';
  }

  // ==================== AGGREGATE STATISTICS ====================

  /// Get complete statistics summary
  StatsData getStatsSummary(int steps) {
    final distance = getDistance(steps);
    final calories = getCalories(steps);
    final duration = getDuration(steps);

    return StatsData(
      distance: distance,
      calories: calories,
      duration: duration,
    );
  }

  /// Get extended statistics with multiple metrics
  Map<String, dynamic> getExtendedStats(int steps) {
    return {
      'steps': steps,
      'distanceKm': getDistance(steps),
      'distanceMiles': getDistanceInMiles(steps),
      'caloriesBurned': getCalories(steps),
      'durationMinutes': getDuration(steps),
      'durationSeconds': getDurationInSeconds(steps),
      'paceMinutesPerKm': getPaceMinutesPerKm(steps),
      'paceFormatted': getPaceFormatted(steps),
      'stepsPerMinute': getCurrentStepRate(),
      'avgStepsPerHour': getAverageStepsPerHour(),
      'goalProgress': getGoalProgress(steps),
      'remainingSteps': getRemainingSteps(steps),
      'goalAchieved': isDailyGoalAchieved(steps),
    };
  }

  // ==================== USER PROFILE MANAGEMENT ====================

  /// Update user profile
  void updateUserProfile(UserProfile profile) {
    userProfile = profile;
  }

  /// Load user profile from Firestore (if exists)
  Future<void> loadProfileFromDb() async {
    try {
      final profile = await DatabaseService().getUserProfile();
      if (profile != null) {
        userProfile = profile;
      }
    } catch (e) {
      // ignore errors for now
    }
  }

  /// Update specific user metric
  void updateUserMetric({
    double? weight,
    double? strideLength,
    int? dailyGoalSteps,
    String? activityLevel,
  }) {
    userProfile = userProfile.copyWith(
      weight: weight,
      strideLength: strideLength,
      dailyGoalSteps: dailyGoalSteps,
      activityLevel: activityLevel,
    );
  }

  // ==================== HELPER METHODS ====================

  /// Clear all step history (useful for daily reset)
  void clearHistory() {
    _stepHistory.clear();
  }

  /// Load step history from Firestore for current user
  Future<void> loadStepHistoryFromDb() async {
    try {
      final items = await DatabaseService().getStepHistory();
      _stepHistory.clear();
      _stepHistory.addAll(items);
    } catch (e) {
      // ignore for now
    }
  }

  /// Get step history
  List<StepData> getStepHistory() {
    return List.unmodifiable(_stepHistory);
  }
}
