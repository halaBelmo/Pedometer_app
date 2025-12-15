import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseExporter {

  // Copie la DB dans un dossier accessible par l'app
  static Future<String> exportDatabaseLocally(String dbName) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/$dbName';

    final dbPath = await getDatabasesPath();
    final sourcePath = join(dbPath, dbName);

    final sourceFile = File(sourcePath);
    final targetFile = File(path);

    await sourceFile.copy(targetFile.path);
    print('✅ DB exportée localement : $path');
    return targetFile.path;
  }
}
