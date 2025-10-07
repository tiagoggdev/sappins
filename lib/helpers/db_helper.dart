import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pin.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sapins.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sapins (
            reference INTEGER PRIMARY KEY AUTOINCREMENT,
            set_name TEXT,
            pin TEXT,
            stock INTEGER,
            received INTEGER,
            sold INTEGER,
            price REAL
          )
        ''');
      },
    );
  }

  static Future<void> insertPines(List<Pin> pines) async {
    final db = await database;
    for (var pin in pines) {
      await db.insert('sapins', pin.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  static Future<List<Pin>> getPines() async {
    final db = await database;
    final result = await db.query('sapins');
    return result.map((e) => Pin.fromMap(e)).toList();
  }

  static Future<void> sellPin(Pin pin) async {
    final db = await database;
    if (pin.stock > 0) {
      await db.update(
        'sapins',
        {'stock': pin.stock - 1},
        where: 'reference = ?',
        whereArgs: [pin.reference],
      );
    }
  }

  static Future<void> cleanBd() async {
    final db = await database;
    await db.delete('sapins');
  }
}
