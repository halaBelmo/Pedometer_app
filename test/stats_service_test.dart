// import 'package:pedo_metreapp/services/stats_service.dart';
// import 'package:pedo_metreapp/models/user_profile.dart';
// import 'package:pedo_metreapp/models/step_data.dart';

// void main() {
//   // Test StatsService
//   print('=== Real-time Statistics Calculations Service Test ===\n');

//   final statsService = StatsService();

//   // Test 1: Basic calculations with default user
//   print('Test 1: Basic Calculations (10,000 steps)');
//   print('----------------------------------------');
//   final steps = 10000;
//   print('Steps: $steps');
//   print('Distance: ${statsService.getDistance(steps).toStringAsFixed(2)} km');
//   print('Distance: ${statsService.getDistanceInMiles(steps).toStringAsFixed(2)} miles');
//   print('Calories: ${statsService.getCalories(steps).toStringAsFixed(2)} kcal');
//   print('Duration: ${statsService.getDuration(steps)} minutes');
//   print('Pace: ${statsService.getPaceFormatted(steps)}\n');

//   // Test 2: Different user profiles
//   print('Test 2: Different User Profiles');
//   print('--------------------------------');

//   // Lightweight user
//   statsService.updateUserProfile(UserProfile(
//     name: 'Alex',
//     age: 25,
//     weight: 60, // kg
//     height: 165,
//     strideLength: 0.70,
//     dailyGoalSteps: 10000,
//   ));

//   print('Lightweight User (60kg):');
//   print('Calories for 10k steps: ${statsService.getCalories(steps).toStringAsFixed(2)} kcal\n');

//   // Heavyweight user
//   statsService.updateUserProfile(UserProfile(
//     name: 'Bob',
//     age: 40,
//     weight: 90, // kg
//     height: 180,
//     strideLength: 0.80,
//     dailyGoalSteps: 8000,
//   ));

//   print('Heavyweight User (90kg):');
//   print('Calories for 10k steps: ${statsService.getCalories(steps).toStringAsFixed(2)} kcal\n');

//   // Test 3: Goal tracking
//   print('Test 3: Goal Tracking');
//   print('---------------------');
//   statsService.updateUserProfile(UserProfile.defaultProfile());

//   for (int s in [2500, 5000, 7500, 10000, 12000]) {
//     final progress = statsService.getGoalProgress(s);
//     final remaining = statsService.getRemainingSteps(s);
//     final achieved = statsService.isDailyGoalAchieved(s);
//     print('$s steps: ${(progress * 100).toStringAsFixed(0)}% complete, '
//         '$remaining remaining, achieved: $achieved');
//   }
//   print();

//   // Test 4: Extended statistics
//   print('Test 4: Extended Statistics (8500 steps)');
//   print('---------------------------------------');
//   final extended = statsService.getExtendedStats(8500);
//   extended.forEach((key, value) {
//     if (value is double) {
//       print('$key: ${value.toStringAsFixed(2)}');
//     } else {
//       print('$key: $value');
//     }
//   });
//   print();

//   // Test 5: Speed variations
//   print('Test 5: Calories by Walking Speed');
//   print('----------------------------------');
//   final speeds = {
//     'Very Slow (2.0 m/s)': 2.0,
//     'Slow (2.5 m/s)': 2.5,
//     'Moderate (3.5 m/s)': 3.5,
//     'Brisk (4.5 m/s)': 4.5,
//   };

//   speeds.forEach((label, speed) {
//     final cals = statsService.getCalories(10000, speed: speed);
//     print('$label: ${cals.toStringAsFixed(2)} kcal');
//   });
//   print();

//   // Test 6: Activity level adjustments
//   print('Test 6: Calories by Activity Level');
//   print('----------------------------------');
//   final levels = ['Sedentary', 'Light', 'Moderate', 'Active', 'Very Active'];

//   for (var level in levels) {
//     statsService.updateUserMetric(activityLevel: level);
//     final cals = statsService.getCaloriesWithActivityLevel(10000);
//     print('$level: ${cals.toStringAsFixed(2)} kcal');
//   }
//   print();

//   print('=== All Tests Completed Successfully ===');
// }
