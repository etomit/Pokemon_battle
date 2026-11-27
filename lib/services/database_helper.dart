import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Stockage local des comptes et de l'historique des combats :
/// SQLite sur mobile/desktop, Hive sur le web.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;
  static late BoxCollection _hiveCollection;

  DatabaseHelper._();

  /// À appeler une seule fois au démarrage (voir `main`).
  Future<void> init() async {
    if (kIsWeb) {
      await Hive.initFlutter();
      _hiveCollection = await BoxCollection.open(
        'pokemon_battle_db',
        {'accounts', 'battle_history'},
        path: '.',
      );
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    return _database ??= await _initDB('pokemon_battle.db');
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    return databaseFactory.openDatabase(
      join(dbPath, fileName),
      options: OpenDatabaseOptions(version: 1, onCreate: _createDB),
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE battle_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        result TEXT,
        user_team TEXT,
        opponent_team TEXT,
        date TEXT,
        FOREIGN KEY (username) REFERENCES accounts (username) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> insertAccount(String username, String password) async {
    final account = {'username': username, 'password': password};
    if (kIsWeb) {
      final accountsBox = await _hiveCollection.openBox('accounts');
      await accountsBox.put(username, account);
    } else {
      final db = await database;
      await db.insert('accounts', account);
    }
  }

  Future<void> insertBattle(String username, String result, String userTeam, String opponentTeam) async {
    final date = DateTime.now().toIso8601String();
    final battle = {
      'username': username,
      'result': result,
      'user_team': userTeam,
      'opponent_team': opponentTeam,
      'date': date,
    };
    if (kIsWeb) {
      final battleBox = await _hiveCollection.openBox('battle_history');
      await battleBox.put(date, battle);
    } else {
      final db = await database;
      await db.insert('battle_history', battle);
    }
  }

  Future<Map<String, dynamic>?> getUser(String username) async {
    if (kIsWeb) {
      final accountsBox = await _hiveCollection.openBox('accounts');
      final user = await accountsBox.get(username);
      return user != null ? Map<String, dynamic>.from(user) : null;
    } else {
      final db = await database;
      final result = await db.query('accounts', where: 'username = ?', whereArgs: [username], limit: 1);
      return result.isNotEmpty ? result.first : null;
    }
  }

  /// Historique des combats d'un utilisateur.
  Future<List<Map<String, dynamic>>> getBattleHistory(String username) async {
    if (kIsWeb) {
      final battleBox = await _hiveCollection.openBox('battle_history');
      final battleData = await battleBox.getAllValues();
      return battleData.values
          .map((e) => Map<String, dynamic>.from(e))
          .where((battle) => battle['username'] == username)
          .toList();
    } else {
      final db = await database;
      return db.query('battle_history', where: 'username = ?', whereArgs: [username]);
    }
  }
}
