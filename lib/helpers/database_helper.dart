import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/hike.dart';
import '../models/observation.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'hikes.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hikes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        parkingAvailable INTEGER NOT NULL,
        length REAL NOT NULL,
        difficulty TEXT NOT NULL,
        description TEXT,
        trailType TEXT NOT NULL,
        companions TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE observations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hikeId INTEGER NOT NULL,
        observation TEXT NOT NULL,
        time TEXT NOT NULL,
        comments TEXT,
        FOREIGN KEY (hikeId) REFERENCES hikes (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Hikes CRUD ---

  Future<int> insertHike(Hike hike) async {
    Database db = await database;
    return await db.insert('hikes', hike.toMap());
  }

  Future<List<Hike>> getHikes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('hikes');
    return List.generate(maps.length, (i) {
      return Hike.fromMap(maps[i]);
    });
  }

  Future<int> updateHike(Hike hike) async {
    Database db = await database;
    return await db.update(
      'hikes',
      hike.toMap(),
      where: 'id = ?',
      whereArgs: [hike.id],
    );
  }

  Future<int> deleteHike(int id) async {
    Database db = await database;
    return await db.delete(
      'hikes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllHikes() async {
    Database db = await database;
    return await db.delete('hikes');
  }

  Future<List<Hike>> searchHikes(String name, String? location, double? length, String? date) async {
    Database db = await database;
    String whereString = 'name LIKE ?';
    List<dynamic> whereArgs = ['%$name%'];

    if (location != null && location.isNotEmpty) {
      whereString += ' AND location LIKE ?';
      whereArgs.add('%$location%');
    }
    if (length != null && length > 0) {
      whereString += ' AND length >= ?';
      whereArgs.add(length);
    }
     if (date != null && date.isNotEmpty) {
      whereString += ' AND date = ?';
      whereArgs.add(date);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'hikes',
      where: whereString,
      whereArgs: whereArgs,
    );
    
    return List.generate(maps.length, (i) {
      return Hike.fromMap(maps[i]);
    });
  }



  Future<int> insertObservation(Observation observation) async {
    Database db = await database;
    return await db.insert('observations', observation.toMap());
  }

  Future<List<Observation>> getObservationsForHike(int hikeId) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'observations',
      where: 'hikeId = ?',
      whereArgs: [hikeId],
    );
    return List.generate(maps.length, (i) {
      return Observation.fromMap(maps[i]);
    });
  }

   Future<int> updateObservation(Observation observation) async {
    Database db = await database;
    return await db.update(
      'observations',
      observation.toMap(),
      where: 'id = ?',
      whereArgs: [observation.id],
    );
  }

  Future<int> deleteObservation(int id) async {
    Database db = await database;
    return await db.delete(
      'observations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}