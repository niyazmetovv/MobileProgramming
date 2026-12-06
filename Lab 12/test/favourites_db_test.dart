import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _samplePerson(String uuid, String firstName) {
  return Person(
    uuid: uuid,
    firstName: firstName,
    lastName: 'User',
    email: '$firstName@example.com',
    phone: '123456',
    city: 'Tashkent',
    country: 'Uzbekistan',
    postcode: '100000',
    nat: 'UZ',
    age: 25,
    thumbnail: 'https://example.com/t.jpg',
    picture: 'https://example.com/l.jpg',
    birthday: DateTime.utc(2001, 5, 10),
    latitude: 41.3,
    longitude: 69.2,
    idValue: null,
  );
}

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all() returns newest first and duplicate add keeps count at 2', () async {
    final p1 = _samplePerson('u1', 'First');
    final p2 = _samplePerson('u2', 'Second');

    await db.add(p1, savedAt: 1000);
    await db.add(p2, savedAt: 2000);

    final list = await db.all();
    expect(list.map((p) => p.uuid).toList(), ['u2', 'u1']);

    await db.add(p1, savedAt: 3000);
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    final p1 = _samplePerson('u1', 'First');
    await db.add(p1, savedAt: 1000);
    expect(await db.isFavourite('u1'), true);

    await db.remove('u1');
    expect(await db.isFavourite('u1'), false);
  });
}
