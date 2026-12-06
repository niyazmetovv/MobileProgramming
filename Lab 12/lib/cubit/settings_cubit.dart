import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/settings_store.dart';

class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  Settings copyWith({
    bool? darkMode,
    int? pageSize,
    List<String>? nationalities,
  }) {
    return Settings(
      darkMode: darkMode ?? this.darkMode,
      pageSize: pageSize ?? this.pageSize,
      nationalities: nationalities ?? this.nationalities,
    );
  }
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
      : super(Settings(
          darkMode: _store.darkMode,
          pageSize: _store.pageSize,
          nationalities: _store.nationalities,
        ));

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  Future<void> toggleNationality(String code) async {
    final next = [...state.nationalities];
    if (next.contains(code)) {
      next.remove(code);
    } else {
      next.add(code);
    }
    await _store.setNationalities(next);
    emit(state.copyWith(nationalities: next));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(Settings(
      darkMode: _store.darkMode,
      pageSize: _store.pageSize,
      nationalities: _store.nationalities,
    ));
  }
}
