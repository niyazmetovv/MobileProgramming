import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('empty store gives defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    expect(store.seed, isNotEmpty);
  });

  test('saved pageSize and nationalities persist across store instances', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs1 = await SharedPreferences.getInstance();
    final store1 = SettingsStore(prefs1);

    await store1.setPageSize(50);
    await store1.setNationalities(['us', 'gb']);

    final prefs2 = await SharedPreferences.getInstance();
    final store2 = SettingsStore(prefs2);

    expect(store2.pageSize, 50);
    expect(store2.nationalities, ['us', 'gb']);
  });
}
