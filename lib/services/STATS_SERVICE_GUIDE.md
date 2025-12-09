# Real-time Statistics Calculations Service Guide

## Overview

The `StatsService` is a singleton that provides comprehensive real-time calculations for pedometer statistics. It uses scientific formulas (MET values, biomechanics) for accurate health metrics.

## Quick 

```dart
// Get singleton instance
final statsService = StatsService();

// Calculate statistics for 8000 steps
final stats = statsService.getStatsSummary(8000);
print('Distance: ${stats.distance.toStringAsFixed(2)} km');
print('Calories: ${stats.calories.toStringAsFixed(2)} kcal');
print('Duration: ${stats.duration} minutes');
```

## Key Features

### 1. Distance Calculations

```dart
// Distance in kilometers
double distKm = statsService.getDistance(10000);

// Distance in miles
double distMiles = statsService.getDistanceInMiles(10000);

// Custom stride length
double customDist = statsService.getDistance(
  10000,
  strideLength: 0.80, // 80cm
);
```

**Default stride length:** 76.2cm (average adult)

---

### 2. Calories Calculation

Uses **MET (Metabolic Equivalent) Formula:**
```
Calories = MET × Weight(kg) × Duration(hours)
```

```dart
// Basic calories (uses user profile weight)
double calories = statsService.getCalories(10000);

// With custom parameters
double calories = statsService.getCalories(
  10000,
  weight: 75,      // kg
  speed: 1.5,      // m/s
  strideLength: 0.75,
);

// Activity-adjusted calories
double adjustedCalories = statsService.getCaloriesWithActivityLevel(10000);
```

**MET Values (by speed):**
- < 2.4 km/h: 2.0 (very slow)
- 2.4-3.2 km/h: 2.8 (slow)
- 3.2-4.0 km/h: 3.5 (moderate) ⭐ default
- 4.0-4.8 km/h: 4.0 (brisk)
- 4.8-5.6 km/h: 5.0 (very brisk)
- > 5.6 km/h: 6.0 (athlete pace)

---

### 3. Duration Calculations

```dart
// Duration in minutes
int minutes = statsService.getDuration(10000);

// Duration in seconds
int seconds = statsService.getDurationInSeconds(10000);

// Custom speed
int duration = statsService.getDuration(
  10000,
  speed: 2.0, // m/s
);
```

**Default speed:** 1.4 m/s (moderate walking pace)

---

### 4. Pace Calculations

```dart
// Pace in minutes per kilometer
double pace = statsService.getPaceMinutesPerKm(10000);

// Pace in minutes per mile
double paceMiles = statsService.getPaceMinutesPerMile(10000);

// Formatted pace (MM:SS/km)
String formatted = statsService.getPaceFormatted(10000);
// Output: "5:24/km"
```

---

### 5. Goal Tracking

```dart
// Progress towards daily goal (0.0 to 1.0)
double progress = statsService.getGoalProgress(8000);
// For 10000 step goal: progress = 0.8

// Remaining steps
int remaining = statsService.getRemainingSteps(8000);
// For 10000 step goal: remaining = 2000

// Check if goal achieved
bool achieved = statsService.isDailyGoalAchieved(10000);
```

---

### 6. Step Rate & Averages

```dart
// Current step rate (steps per minute)
double stepRate = statsService.getCurrentStepRate();

// Average steps per hour (from history)
double avgPerHour = statsService.getAverageStepsPerHour();
```

---

### 7. User Profile Management

```dart
// Get complete statistics summary
var stats = statsService.getStatsSummary(10000);

// Get extended metrics
Map<String, dynamic> extended = statsService.getExtendedStats(10000);
// Returns:
// {
//   'steps': 10000,
//   'distanceKm': 7.62,
//   'distanceMiles': 4.73,
//   'caloriesBurned': 265.5,
//   'durationMinutes': 90,
//   'durationSeconds': 5400,
//   'paceMinutesPerKm': 5.24,
//   'paceFormatted': '5:24/km',
//   'stepsPerMinute': 1.85,
//   'avgStepsPerHour': 110.0,
//   'goalProgress': 1.0,
//   'remainingSteps': 0,
//   'goalAchieved': true,
// }
```

---

### 8. Update User Profile

```dart
// Update entire profile
statsService.updateUserProfile(
  UserProfile(
    name: 'John',
    age: 28,
    weight: 75,
    height: 180,
    strideLength: 0.79,
    dailyGoalSteps: 12000,
    activityLevel: 'Active',
  ),
);

// Update specific metrics
statsService.updateUserMetric(
  weight: 72,
  strideLength: 0.78,
  dailyGoalSteps: 11000,
  activityLevel: 'Very Active',
);
```

---

## Implementation Examples

### Example 1: Display Daily Statistics Widget

```dart
class DailyStatsWidget extends StatefulWidget {
  @override
  State<DailyStatsWidget> createState() => _DailyStatsWidgetState();
}

class _DailyStatsWidgetState extends State<DailyStatsWidget> {
  final statsService = StatsService();
  int currentSteps = 8500;

  @override
  Widget build(BuildContext context) {
    final stats = statsService.getExtendedStats(currentSteps);

    return Column(
      children: [
        StatCard(
          icon: Icons.directions_walk,
          label: 'Steps',
          value: '${stats['steps']}',
          unit: 'steps',
        ),
        StatCard(
          icon: Icons.map,
          label: 'Distance',
          value: '${(stats['distanceKm'] as double).toStringAsFixed(2)}',
          unit: 'km',
        ),
        StatCard(
          icon: Icons.local_fire_department,
          label: 'Calories',
          value: '${(stats['caloriesBurned'] as double).toStringAsFixed(0)}',
          unit: 'kcal',
        ),
        StatCard(
          icon: Icons.timer,
          label: 'Duration',
          value: '${stats['durationMinutes']}',
          unit: 'min',
        ),
        LinearProgressIndicator(
          value: stats['goalProgress'],
          minHeight: 10,
        ),
        Text('${stats['remainingSteps']} steps to goal'),
      ],
    );
  }
}
```

### Example 2: Real-time Step Counter

```dart
class StepCounterScreen extends StatefulWidget {
  @override
  State<StepCounterScreen> createState() => _StepCounterScreenState();
}

class _StepCounterScreenState extends State<StepCounterScreen> {
  final statsService = StatsService();
  int steps = 0;

  void onStepDetected(int stepCount) {
    setState(() {
      steps = stepCount;
      // Add to history for rate calculations
      statsService.addStepData(
        StepData(steps: steps, timestamp: DateTime.now()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pace = statsService.getPaceFormatted(steps);
    final stepRate = statsService.getCurrentStepRate().toStringAsFixed(1);

    return Column(
      children: [
        Text('$steps steps', style: TextStyle(fontSize: 48)),
        Text('Pace: $pace', style: TextStyle(fontSize: 16)),
        Text('Rate: $stepRate steps/min', style: TextStyle(fontSize: 14)),
      ],
    );
  }
}
```

### Example 3: User Profile Setup

```dart
void setupUserProfile() {
  final statsService = StatsService();

  // Create custom profile
  final profile = UserProfile(
    name: 'Jane Doe',
    age: 35,
    weight: 65,
    height: 165,
    strideLength: 0.71, // Women average ~71cm
    dailyGoalSteps: 8000,
    activityLevel: 'Moderate',
  );

  statsService.updateUserProfile(profile);

  // Now all calculations use Jane's metrics
  print(statsService.getCalories(10000)); // Based on 65kg weight
}
```

---

## Scientific Accuracy

The service uses evidence-based calculations:

1. **Distance**: Simple stride × steps conversion (biomechanically proven)
2. **Calories**: MET formula from CDC/WHO standards
3. **Duration**: Based on average walking speeds (1.4 m/s = 5 km/h)
4. **Pace**: Standard athletic pace calculations

**Note:** Results are estimates. Actual values depend on terrain, fitness level, and individual physiology.

---

## Performance Considerations

- All calculations are O(1) - instant results
- Step history stored in memory (use SQLite for persistence)
- Singleton pattern ensures single instance across app
- No external API calls needed

---

## Future Enhancements

- [ ] Historical trend analysis
- [ ] Personalized MET calculation based on fitness level
- [ ] Integration with health APIs (HealthKit, Google Fit)
- [ ] Machine learning for stride prediction
- [ ] Weather/terrain adjustment factors
