import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'person_details_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favUuids = context.watch<FavouritesCubit>().state.uuids;

    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavouritesScreen()),
              );
            },
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            child: const Text('Settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          if (state is PeopleLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PeopleError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<PeopleCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is PeopleLoaded) {
            final people = state.people;
            return RefreshIndicator(
              onRefresh: () => context.read<PeopleCubit>().refresh(),
              child: ListView.builder(
                itemCount: people.length + 1,
                itemBuilder: (context, index) {
                  if (index == people.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: state.loadingMore
                            ? const CircularProgressIndicator()
                            : OutlinedButton(
                                onPressed: () =>
                                    context.read<PeopleCubit>().loadMore(),
                                child: Text(
                                  'Load more (${people.length} shown)',
                                ),
                              ),
                      ),
                    );
                  }
                  final person = people[index];
                  return PersonTile(
                    person: person,
                    isFavourite: favUuids.contains(person.uuid),
                    onToggleFavourite: () =>
                        context.read<FavouritesCubit>().toggle(person),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PersonDetailsScreen(person: person),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
