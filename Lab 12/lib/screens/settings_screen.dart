import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _availableNats = ['us', 'gb', 'fr', 'de', 'es', 'dk', 'nl', 'au'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: (val) => cubit.setDarkMode(val),
              ),
              const SizedBox(height: 16),
              const Text(
                'People per page',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final size in [10, 20, 50])
                    ChoiceChip(
                      label: Text('$size'),
                      selected: settings.pageSize == size,
                      onSelected: (_) => cubit.setPageSize(size),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Nationalities',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final nat in _availableNats)
                    FilterChip(
                      label: Text(nat.toUpperCase()),
                      selected: settings.nationalities.contains(nat),
                      onSelected: (_) => cubit.toggleNationality(nat),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => cubit.reset(),
                child: const Text('Reset settings'),
              ),
            ],
          );
        },
      ),
    );
  }
}
