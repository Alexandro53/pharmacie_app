import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'pharmacy.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pharmacies.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pharmacies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');
  }

  // CREATE - Ajouter une pharmacie
  Future<int> createPharmacy(Pharmacy pharmacy) async {
    final db = await database;
    return await db.insert('pharmacies', pharmacy.toMap());
  }

  // READ - Lire toutes les pharmacies
  Future<List<Pharmacy>> readAllPharmacies() async {
    final db = await database;
    final result = await db.query('pharmacies');
    return result.map((json) => Pharmacy.fromMap(json)).toList();
  }

  // READ - Lire une pharmacie
  Future<Pharmacy?> readPharmacy(int id) async {
    final db = await database;
    final maps = await db.query('pharmacies', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return Pharmacy.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE - Modifier une pharmacie
  Future<int> updatePharmacy(Pharmacy pharmacy) async {
    final db = await database;
    return db.update(
      'pharmacies',
      pharmacy.toMap(),
      where: 'id = ?',
      whereArgs: [pharmacy.id],
    );
  }

  // DELETE - Supprimer une pharmacie
  Future<int> deletePharmacy(int id) async {
    final db = await database;
    return await db.delete('pharmacies', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
