# Lab 12 Notes

## Part 1

1. With `seed=lab12` both runs give the exact same 3 people (Douglas, Ibralina, ایلیا). When i removed the seed it gave different people and a new random seed in `info` each time. Seed matters so page 2 continues the same list instead of getting random people again, and for tests so the data doesnt change.

2. Nested 2 levels deep is `location.coordinates`. A number sent as a string is `coordinates.latitude` (`"87.3217"`). For unique id we can use `login.uuid`.

3. Running `results=20` with `nat=us,gb,nl` gave both `int` and `String` for `postcode.runtimeType`.

4. Adding `gender=female` with `seed=lab12` still returned male and female users, so the api ignores gender when a seed is set.

5. `info` only has `seed`, `results`, `page` and `version`, there is no `total`. That means Load more cant know when the list ends so it just keeps loading pages until one comes back empty.

## Part 2

1. `"-69.8246"` is a string in the json, so `as double` compiles fine and then crashes at runtime with a `TypeError`. You have to use `double.parse(...)`.

2. Ignoring keys we dont need keeps the model simpler and stops it from crashing if the api removes extra fields later, plus we dont end up storing things like `login.password` or hashes by accident.

## Part 3

1. Retry keeps the same seed because the request just failed and we want that same page again. Pull to refresh changes the seed because the user wants new people.

2. Lab 11 had `/products/id` to fetch extra details for one item. Here randomuser.me has no single user endpoint and sends all fields in the list response already.

## Part 4

1. Theme belongs in `shared_preferences` since its just one bool. Login token does not belong there because prefs are not encrypted. 500 favourite people do not belong there because big lists that you search and sort need SQLite. Last seed belongs in prefs since its just one small string.

2. Compiler wont catch a typo in a key name because its just a plain string. At runtime the getter gets `null` and shows the default value, so the user thinks the setting didnt save.

3. In Android Studio Device Explorer it is an xml file at `/data/data/<package>/shared_prefs/FlutterSharedPreferences.xml`, and keys get `flutter.` added in front like `flutter.dark_mode`.

4. Uninstalling deletes the app data folder so after reinstalling all settings go back to defaults.

## Part 5

For T16 i stored `birthday` as `TEXT` using `toIso8601String()` and `DateTime.parse()`, `latitude` and `longitude` as `REAL`, and `id_value` as nullable `TEXT`.

1. Putting `O'Brien` directly inside the SQL string closes the quote early and throws a syntax error (and causes SQL injection). Using `whereArgs` with `?` passes it as data instead of SQL code.

2. A phone that already had the v1 db file doesnt run `onCreate` again, so the new columns are missing and it throws `no such column`. Two fixes are uninstalling the app or raising `version` and running `ALTER TABLE` in `onUpgrade`. Only `onUpgrade` is okay for real users since uninstalling deletes all their saved favourites.

3. It saves the whole person because the api has no way to fetch someone by `uuid` and the favourites page needs to work offline.

4. `SELECT nat, COUNT(*) FROM favourites GROUP BY nat` groups the saved rows by country code and counts how many favourites are in each one.

## Checkpoint Questions

1. First `response.body` is a `String` in `people_api.dart`, `jsonDecode` makes it a `Map<String, dynamic>`, then `PeoplePage.fromJson` and `Person.fromJson` in `models` turn it into `Person` objects. `PeopleCubit` emits `PeopleLoaded` with `List<Person>`. When you star someone `FavouritesDb.add` calls `person.toMap()` to get a `Map<String, Object?>` row and inserts it into sqlite. After restarting offline, `FavouritesDb.all` reads the rows back with `Person.fromMap`, `FavouritesCubit` emits `FavouritesState`, and `FavouritesScreen` builds `PersonTile` from it.

2. Network gives fresh random people (cant be in prefs or sqlite since new pages come from the server). `shared_preferences` keeps dark mode, page size, nationalities and last seed (small key value settings, api doesnt save them and sqlite is too much for 4 values). SQLite keeps favourite `Person` rows (needs offline search and sorting which prefs cant do and api cant store).

3. `seed` locks the random order on the server so `page=1`, `page=2` etc belong to the same list. Saving the seed lets the app load the same people again after you restart it.

4. `onCreate` runs once when the db file doesnt exist yet. `onUpgrade` runs when the db file on the phone has a lower version than the code. If you tell users to reinstall for a schema change they lose all saved favourites and notes.

5. `?` with `whereArgs` stops quotes like `O'Brien` from breaking SQL syntax or causing injection. Constant keys prevent typos where a getter reads `null` while the setter writes to a different key name.
