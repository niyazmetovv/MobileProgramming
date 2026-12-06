import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  Future<void> _editNote(BuildContext context, Person person) async {
    final controller = TextEditingController(text: person.note ?? '');
    final cubit = context.read<FavouritesCubit>();

    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'write a short note'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('save'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (saved != null) {
      await cubit.updateNote(person.uuid, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total: ${state.uuids.length}'),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'search by name',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) =>
                          context.read<FavouritesCubit>().search(value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : state.people.isEmpty
                        ? const Center(child: Text('no favourites yet'))
                        : ListView.builder(
                            itemCount: state.people.length,
                            itemBuilder: (context, index) {
                              final person = state.people[index];
                              return Dismissible(
                                key: ValueKey(person.uuid),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                onDismissed: (_) => context
                                    .read<FavouritesCubit>()
                                    .remove(person.uuid),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: PersonTile(
                                        person: person,
                                        isFavourite: true,
                                        onToggleFavourite: () => context
                                            .read<FavouritesCubit>()
                                            .toggle(person),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  PersonDetailsScreen(
                                                person: person,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_note),
                                      onPressed: () =>
                                          _editNote(context, person),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}
