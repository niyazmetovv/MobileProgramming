// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {
    'results': '3',
    'seed': 'lab12',
  });
  final response = await http.get(uri);
  print(response.statusCode);
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final people = json['results'] as List;
  print(people.length);
  for (final p in people) {
    print('${p['name']['first']}: ${p['location']['postcode'].runtimeType}');
  }
  print(json['info']);
}

// Part 1 notes
// 1. with seed=lab12 both runs give the same three people (Douglas, Ibralina, ایلیا), without seed it gives different people and a new random seed every time. seed matters so page 2 continues the same list and so tests stay repeatable
// 2. nested two levels deep is location.coordinates, number sent as string is coordinates.latitude ("87.3217"), unique id is login.uuid
// 3. with results=20 and nat=us,gb,nl postcode runtimeType prints both int and String
// 4. adding gender=female with seed=lab12 still gave male and female (Douglas, Ibralina, ایلیا) so the seed ignores gender
// 5. info has seed, results, page and version with no total, so a Load more button cannot tell how many items are left and just keeps loading until a page comes back empty
