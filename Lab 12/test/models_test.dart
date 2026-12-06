import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('PeoplePage parses fixture with String postcode and double coordinates', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);

    expect(page.people.length, 3);
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    final first = page.people.first;
    expect(first.postcode, isA<String>());
    expect(first.latitude, isA<double>());
    expect(first.longitude, isA<double>());
  });

  test('Person handles int postcode and null id.value without crashing', () {
    final map = <String, dynamic>{
      'name': {'first': 'Ali', 'last': 'Vali'},
      'location': {
        'city': 'Tashkent',
        'country': 'Uzbekistan',
        'postcode': 12345,
        'coordinates': {'latitude': '41.3111', 'longitude': '69.2797'},
      },
      'email': 'ali@example.com',
      'login': {'uuid': 'uuid-1'},
      'dob': {'date': '2000-01-01T00:00:00.000Z', 'age': 26},
      'phone': '+998901234567',
      'id': {'name': 'SSN', 'value': null},
      'picture': {
        'thumbnail': 'https://example.com/thumb.jpg',
        'large': 'https://example.com/large.jpg',
      },
      'nat': 'UZ',
    };

    final person = Person.fromJson(map);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 41.3111);
  });
}
