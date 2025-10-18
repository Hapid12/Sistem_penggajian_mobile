import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/karyawan.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'penggajian.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE karyawan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            jabatan TEXT NOT NULL,
            gajiPokok INTEGER NOT NULL,
            tunjangan INTEGER NOT NULL,
            potongan INTEGER NOT NULL,
            totalGaji INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertKaryawan(Karyawan karyawan) async {
    final db = await database;
    return await db.insert(
      'karyawan',
      karyawan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Karyawan>> getKaryawanList() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('karyawan');
    return maps.map((m) => Karyawan.fromMap(m)).toList();
  }

  Future<int> updateKaryawan(Karyawan karyawan) async {
    final db = await database;
    return await db.update(
      'karyawan',
      karyawan.toMap(),
      where: 'id = ?',
      whereArgs: [karyawan.id],
    );
  }

  Future<int> deleteKaryawan(int id) async {
    final db = await database;
    return await db.delete('karyawan', where: 'id = ?', whereArgs: [id]);
  }
}
