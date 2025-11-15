import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// DatabaseHelper Class
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'users.db'); // Database name
    return await openDatabase(path, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE user(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nom TEXT,
          prenom TEXT,
          email TEXT UNIQUE,
          date_naissance TEXT,
          mot_de_passe TEXT
        )
      ''');
    }, version: 1);
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('user', user);
  }



  Future<bool> userExists(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'user',
      where: 'email = ? AND mot_de_passe = ?',
      whereArgs: [email, password],
    );
    return result.isNotEmpty;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure Flutter is initialized for database access
  final dbHelper = DatabaseHelper();



}
