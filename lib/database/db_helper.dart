import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/scan_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  factory DBHelper() => _instance;

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), 'precision_lens.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE scans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        scan_type TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        notes TEXT,
        is_favorite INTEGER DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_scans_timestamp ON scans(timestamp DESC)',
    );
  }

  Future<int> insertScan(ScanModel scan) async {
    final Database db = await database;
    return await db.insert('scans', scan.toMap());
  }

  Future<List<ScanModel>> getAllScans() async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scans',
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) => ScanModel.fromMap(maps[i]));
  }

  Future<List<ScanModel>> searchScans(String query) async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scans',
      where: 'content LIKE ? OR scan_type LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) => ScanModel.fromMap(maps[i]));
  }

  Future<int> deleteScan(int id) async {
    final Database db = await database;
    return await db.delete(
      'scans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearAll() async {
    final Database db = await database;
    await db.delete('scans');
  }

  Future<ScanModel?> getScanByContent(String content,
      {Duration? within}) async {
    final Database db = await database;
    String whereClause = 'content = ?';
    List<dynamic> whereArgs = [content];

    if (within != null) {
      final DateTime cutoff = DateTime.now().subtract(within);
      whereClause += ' AND timestamp > ?';
      whereArgs.add(cutoff.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'scans',
      where: whereClause,
      whereArgs: whereArgs,
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ScanModel.fromMap(maps.first);
  }

  Future<void> close() async {
    final Database db = await database;
    await db.close();
    _database = null;
  }
}
