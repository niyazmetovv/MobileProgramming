import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    this.people = const [],
    this.uuids = const {},
    this.query = '',
    this.loading = true,
  });

  final List<Person> people;
  final Set<String> uuids;
  final String query;
  final bool loading;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesState());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final allPeople = await _db.all();
    final uuids = allPeople.map((p) => p.uuid).toSet();
    final visible = _query.trim().isEmpty
        ? allPeople
        : await _db.search(_query.trim());
    if (isClosed) return;
    emit(FavouritesState(
      people: visible,
      uuids: uuids,
      query: _query,
      loading: false,
    ));
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String text) async {
    _query = text;
    await load();
  }

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
