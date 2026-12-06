import 'person.dart';

class PeoplePage {
  const PeoplePage({
    required this.people,
    required this.seed,
    required this.page,
  });

  final List<Person> people;
  final String seed;
  final int page;

  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as List;
    final info = json['info'] as Map<String, dynamic>;
    return PeoplePage(
      people: [
        for (final item in results)
          Person.fromJson(item as Map<String, dynamic>),
      ],
      seed: info['seed'] as String,
      page: info['page'] as int,
    );
  }
}
