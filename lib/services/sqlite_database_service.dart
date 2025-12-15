import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_profile.dart';
import '../models/step_data.dart';

class LocalDatabaseService {
  static final LocalDatabaseService instance = LocalDatabaseService._internal();
  LocalDatabaseService._internal();
  factory LocalDatabaseService() => instance;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pedometer_app.db');
    print('Database path: $path');


    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        name TEXT PRIMARY KEY,
        age INTEGER,
        weight REAL,
        height REAL,
        strideLength REAL,
        dailyGoalSteps INTEGER,
        activityLevel TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_steps (
        date TEXT PRIMARY KEY,
        steps INTEGER
      )
    ''');
  }

  // ===========================
  // USER PROFILE
  // ===========================
  Future<void> saveUserProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profile',
      {
        'name': profile.name,
        'age': profile.age,
        'weight': profile.weight,
        'height': profile.height,
        'strideLength': profile.strideLength,
        'dailyGoalSteps': profile.dailyGoalSteps,
        'activityLevel': profile.activityLevel,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserProfile?> getUserProfile(String name) async {
    final db = await database;
    final result = await db.query(
      'user_profile',
      where: 'name = ?',
      whereArgs: [name],
    );
    if (result.isEmpty) return null;
    final data = result.first;
    return UserProfile(
      name: data['name'] as String,
      age: data['age'] as int,
      weight: data['weight'] as double,
      height: data['height'] as double,
      strideLength: data['strideLength'] as double,
      dailyGoalSteps: data['dailyGoalSteps'] as int,
      activityLevel: data['activityLevel'] as String,
    );
  }

  // ===========================
  // STEPS
  // ===========================
  String _todayKey() {
    final now = DateTime.now();
    return "${now.year.toString().padLeft(4,'0')}-"
           "${now.month.toString().padLeft(2,'0')}-"
           "${now.day.toString().padLeft(2,'0')}";
  }

  Future<int> getTodaySteps() async {
    final db = await database;
    final today = _todayKey();
    final result = await db.query(
      'daily_steps',
      where: 'date = ?',
      whereArgs: [today],
    );
    if (result.isEmpty) return 0;
    return result.first['steps'] as int;
  }

  Future<int> addSteps(int stepsToAdd) async {
    final db = await database;
    final today = _todayKey();
    final currentSteps = await getTodaySteps();
    final newSteps = currentSteps + stepsToAdd;

    await db.insert(
      'daily_steps',
      {'date': today, 'steps': newSteps},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return newSteps;
  }

  Future<List<StepData>> getStepHistory() async {
    final db = await database;
    final results = await db.query('daily_steps', orderBy: 'date DESC');
    return results.map((row) => StepData(
      steps: row['steps'] as int,
      timestamp: DateTime.parse(row['date'] as String),
    )).toList();
  }
}
