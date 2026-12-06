import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);
  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    this.loadingMore = false,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, [this._settings]) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore? _settings;

  Future<void> load({String? seed}) async {
    emit(const PeopleLoading());
    final activeSeed = seed ?? _settings?.seed ?? 'lab12';
    final pageSize = _settings?.pageSize ?? 20;
    final nats = _settings?.nationalities ?? const <String>[];

    try {
      final page = await _api.getPeople(
        seed: activeSeed,
        results: pageSize,
        nats: nats,
      );
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    emit(PeopleLoaded(
      current.people,
      seed: current.seed,
      page: current.page,
      loadingMore: true,
    ));

    final pageSize = _settings?.pageSize ?? 20;
    final nats = _settings?.nationalities ?? const <String>[];

    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: pageSize,
        nats: nats,
      );
      if (isClosed) return;
      emit(PeopleLoaded(
        [...current.people, ...next.people],
        seed: current.seed,
        page: next.page,
      ));
    } on ApiException {
      if (!isClosed) {
        emit(PeopleLoaded(
          current.people,
          seed: current.seed,
          page: current.page,
        ));
      }
    }
  }

  Future<void> refresh() async {
    final newSeed = DateTime.now().millisecondsSinceEpoch.toString();
    if (_settings != null) {
      await _settings.setSeed(newSeed);
    }
    await load(seed: newSeed);
  }
}

// Part 3 notes
// 1. retry keeps the same seed because the request failed and we want to load that same list again, while pull to refresh changes the seed so the user gets new people
// 2. Lab 11 had a /products/id endpoint for extra detail fields, here randomuser.me has no single-user endpoint and already sends everything inside the list response
