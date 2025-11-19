import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/event.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'events.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            dateTime TEXT NOT NULL,
            isCompleted INTEGER NOT NULL,
            isMissed INTEGER NOT NULL,
            notificationId INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertEvent(EventModel event) async {
    final db = await database;
    return await db.insert('events', event.toMap());
  }

  Future<int> updateEvent(EventModel event) async {
    final db = await database;
    return await db.update(
      'events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<int> deleteEvent(int id) async {
    final db = await database;
    return await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EventModel>> getAllEvents() async {
    final db = await database;
    final res = await db.query('events', orderBy: 'dateTime ASC');
    return res.map((e) => EventModel.fromMap(e)).toList();
  }

  Future<EventModel?> getEventById(int id) async {
    final db = await database;
    final res = await db.query('events', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return EventModel.fromMap(res.first);
  }
}
