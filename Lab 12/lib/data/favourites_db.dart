import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);
  final Database _db;
  static const _table = 'favourites';

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
            uuid       TEXT PRIMARY KEY,
            first_name TEXT NOT NULL,
            last_name  TEXT NOT NULL,
            email      TEXT NOT NULL,
            phone      TEXT NOT NULL,
            city       TEXT NOT NULL,
            country    TEXT NOT NULL,
            postcode   TEXT NOT NULL,
            nat        TEXT NOT NULL,
            age        INTEGER NOT NULL,
            thumbnail  TEXT NOT NULL,
            picture    TEXT NOT NULL,
            birthday   TEXT NOT NULL,
            latitude   REAL NOT NULL,
            longitude  REAL NOT NULL,
            id_value   TEXT,
            note       TEXT,
            saved_at   INTEGER NOT NULL
          )'''),
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE $_table ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb(db);
  }

  Future<void> add(Person person, {int? savedAt}) => _db.insert(
        _table,
        {
          ...person.toMap(),
          'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> count() async {
    final result = await _db.rawQuery('SELECT COUNT(*) FROM $_table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Person>> search(String text) async {
    final pattern = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<void> updateNote(String uuid, String note) => _db.update(
        _table,
        {'note': note},
        where: 'uuid = ?',
        whereArgs: [uuid],
      );

  Future<void> close() => _db.close();
}

// Part 5 notes
// T16. birthday saved as TEXT with toIso8601String() and parsed back with DateTime.parse(), latitude and longitude as REAL, id_value as nullable TEXT
// 1. putting O'Brien directly inside the SQL string closes the single quote early and throws a syntax error (and lets SQL injection happen), whereArgs passes it safely as a bound parameter instead of SQL code
// 2. an existing phone already has the old v1 database file so onCreate does not run again and the new columns are missing, two fixes are uninstalling the app or bumping version and running ALTER TABLE in onUpgrade, only onUpgrade works for real users because reinstalling deletes their saved data
// 3. it stores the whole person because randomuser.me cannot look up a user by uuid and favourites has to work offline with no internet
// 4. SELECT nat, COUNT(*) FROM favourites GROUP BY nat groups the saved rows by country code and shows how many favourites belong to each one
