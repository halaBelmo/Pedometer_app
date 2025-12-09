class UserProfile {
  final String name;
  final int age;
  final double weight; // in kg
  final double height; // in cm
  final double strideLength; // in meters
  final int dailyGoalSteps;
  final String activityLevel; // Sedentary, Light, Moderate, Active

  UserProfile({
    required this.name,
    required this.age,
    required this.weight,
    required this.height,
    required this.strideLength,
    required this.dailyGoalSteps,
    this.activityLevel = 'Moderate',
  });

  // Calculate BMI
  double get bmi => weight / ((height / 100) * (height / 100));

  // Default profile with standard values
  factory UserProfile.defaultProfile() {
    return UserProfile(
      name: 'User',
      age: 30,
      weight: 70, // kg
      height: 170, // cm
      strideLength: 0.762, // 76.2 cm average
      dailyGoalSteps: 10000,
      activityLevel: 'Moderate',
    );
  }

  // Copy with
  UserProfile copyWith({
    String? name,
    int? age,
    double? weight,
    double? height,
    double? strideLength,
    int? dailyGoalSteps,
    String? activityLevel,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      strideLength: strideLength ?? this.strideLength,
      dailyGoalSteps: dailyGoalSteps ?? this.dailyGoalSteps,
      activityLevel: activityLevel ?? this.activityLevel,
    );
  }
}
