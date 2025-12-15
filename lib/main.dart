import 'package:flutter/material.dart';
 import 'package:google_fonts/google_fonts.dart';
 import 'package:firebase_core/firebase_core.dart';
  import 'package:sqflite/sqflite.dart';
  import 'services/sqlite_database_service.dart'; 
  import 'models/user_profile.dart'; 
  import 'services/dataBaseExporter.dart'; 
  import 'screens/auth/authpage.dart';
   Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); 
   await Firebase.initializeApp(); final dbService = LocalDatabaseService.instance;
final profileInDb = await dbService.getUserProfile('User'); 
if (profileInDb == null) { await dbService.saveUserProfile(UserProfile.defaultProfile()); } // ========================== // 3. Ajoute 1 step pour créer la table daily_steps si vide // ========================== 
//await dbService.addSteps(1); 
final profile = await dbService.getUserProfile('User'); 
print('User from DB: ${profile?.name}, ${profile?.age}'); 
final todaySteps = await dbService.getTodaySteps(); 
print('Steps today: $todaySteps'); runApp(const MyApp()); } 
class MyApp extends StatelessWidget { const MyApp({super.key});
 @override Widget build(BuildContext context) { 
  return MaterialApp( debugShowCheckedModeBanner: false, title: 'CercuitRun', 
  theme: ThemeData( brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF121212), 
  textTheme: GoogleFonts.poppinsTextTheme( Theme.of(context).textTheme, ).apply(bodyColor: Colors.white),
   ), home: const Authpage(), ); } }