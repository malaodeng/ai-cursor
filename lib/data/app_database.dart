import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/activity.dart';
import '../models/lead.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final p = join(dbPath, 'zhaosheng.db');
    return openDatabase(
      p,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT,
        description TEXT,
        form_url TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE leads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER,
        name TEXT NOT NULL,
        phone TEXT,
        channel TEXT,
        stage TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        next_follow_at TEXT
      )
    ''');
  }

  // ---- Activities ----
  Future<int> insertActivity(Activity a) async {
    final db = await database;
    return db.insert('activities', a.toMap()..remove('id'));
  }

  Future<List<Activity>> getActivities() async {
    final db = await database;
    final rows = await db.query('activities', orderBy: 'id DESC');
    return rows.map(Activity.fromMap).toList();
  }

  Future<int> deleteActivity(int id) async {
    final db = await database;
    await db.delete('leads', where: 'activity_id = ?', whereArgs: [id]);
    return db.delete('activities', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Leads ----
  Future<int> insertLead(Lead l) async {
    final db = await database;
    return db.insert('leads', l.toMap()..remove('id'));
  }

  Future<int> updateLead(Lead l) async {
    final db = await database;
    return db
        .update('leads', l.toMap(), where: 'id = ?', whereArgs: [l.id]);
  }

  Future<int> deleteLead(int id) async {
    final db = await database;
    return db.delete('leads', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Lead>> getLeads({int? activityId}) async {
    final db = await database;
    final rows = await db.query(
      'leads',
      where: activityId == null ? null : 'activity_id = ?',
      whereArgs: activityId == null ? null : [activityId],
      orderBy: 'id DESC',
    );
    return rows.map(Lead.fromMap).toList();
  }

  Future<Map<String, int>> funnelCounts() async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT stage, COUNT(*) as c FROM leads GROUP BY stage');
    final map = <String, int>{};
    for (final r in rows) {
      map[r['stage'] as String? ?? ''] = (r['c'] as int?) ?? 0;
    }
    return map;
  }
}
