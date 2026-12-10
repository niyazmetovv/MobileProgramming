import 'package:flutter/material.dart';

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const names = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HeroDetail(
                    tag: 'box-$i',
                    titleTag: 'title-$i',
                    label: names[i],
                    color: color,
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(color: color),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(
                          names[i],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.titleTag,
    required this.label,
    required this.color,
  });

  final String tag;
  final String titleTag;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: tag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(height: 260, color: color),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Hero(
              tag: titleTag,
              child: Material(
                type: MaterialType.transparency,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Same tag on two routes: Flutter flies the widget between them.',
            ),
          ),
        ],
      ),
    );
  }
}
