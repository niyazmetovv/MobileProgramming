import 'package:flutter/material.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onTap,
  });

  final Person person;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleText = '${person.city}, ${person.country} · ${person.nat}';
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const CircleAvatar(
            radius: 24,
            child: Icon(Icons.person),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: person.note != null && person.note!.isNotEmpty
          ? Text('$subtitleText\nNote: ${person.note}')
          : Text(subtitleText),
      trailing: IconButton(
        onPressed: onToggleFavourite,
        icon: Icon(
          isFavourite ? Icons.star : Icons.star_border,
          color: isFavourite ? Colors.amber : null,
        ),
      ),
    );
  }
}
