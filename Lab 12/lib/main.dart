import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsStore(prefs);
  final favouritesDb = await FavouritesDb.open();

  runApp(PeopleBookApp(
    settings: settings,
    favouritesDb: favouritesDb,
  ));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favouritesDb,
  });

  final SettingsStore settings;
  final FavouritesDb favouritesDb;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favouritesDb),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(settings)),
          BlocProvider(
            create: (ctx) => PeopleCubit(
              ctx.read<PeopleApi>(),
              settings,
            )..load(),
          ),
          BlocProvider(
            create: (_) => FavouritesCubit(favouritesDb)..load(),
          ),
        ],
        child: BlocListener<SettingsCubit, Settings>(
          listenWhen: (prev, curr) =>
              prev.pageSize != curr.pageSize ||
              prev.nationalities != curr.nationalities,
          listener: (context, state) {
            context.read<PeopleCubit>().load();
          },
          child: BlocBuilder<SettingsCubit, Settings>(
            builder: (context, settingsState) {
              return MaterialApp(
                title: 'People Book',
                themeMode: settingsState.darkMode
                    ? ThemeMode.dark
                    : ThemeMode.light,
                theme: ThemeData(
                  colorSchemeSeed: Colors.indigo,
                  brightness: Brightness.light,
                  useMaterial3: true,
                ),
                darkTheme: ThemeData(
                  colorSchemeSeed: Colors.indigo,
                  brightness: Brightness.dark,
                  useMaterial3: true,
                ),
                home: const PeopleScreen(),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Checkpoint questions
// 1. response.body starts as a String in people_api.dart, jsonDecode turns it into a Map<String, dynamic>, PeoplePage.fromJson and Person.fromJson in models turn it into Person objects, PeopleCubit emits PeopleLoaded with List<Person>, FavouritesDb.add turns a Person into a Map<String, Object?> row with toMap() and saves it in sqlite, then after an offline restart FavouritesDb.all reads the rows back with Person.fromMap, FavouritesCubit emits FavouritesState, and FavouritesScreen builds PersonTile widgets from it
// 2. the network gives fresh random people and cannot live in prefs or sqlite because new batches come from the server, shared_preferences keeps small settings like darkMode, pageSize, nationalities and seed which do not need a table and are not stored on the api, sqlite keeps favourite Person objects because we search and sort them offline and prefs cannot query rows
// 3. seed fixes the random order on the server so page 1, page 2 and so on belong to the same list, and saving the seed lets the app load the exact same people again after restarting
// 4. onCreate runs only the first time when the database file does not exist yet, onUpgrade runs when an existing database has an older version number than the code, if we reinstalled to fix a schema change the user would lose all saved favourites and notes
// 5. passing values with ? and whereArgs keeps them separate from the SQL command so quotes like O'Brien cannot break the query or cause SQL injection, and making preference keys constants avoids typos where a getter reads null while the setter writes to a different key
