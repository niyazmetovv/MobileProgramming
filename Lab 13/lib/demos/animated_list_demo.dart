import 'package:flutter/material.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(
    int item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShoppingListDemo()),
              );
            },
            child: const Text('Shopping list'),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ShoppingEntry {
  const _ShoppingEntry(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  bool _gridMode = false;

  final _items = <_ShoppingEntry>[
    const _ShoppingEntry('Milk', '2 litres'),
    const _ShoppingEntry('Bread', 'whole wheat'),
    const _ShoppingEntry('Rice', '1 kg'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    final entry = _ShoppingEntry(text, 'just added');
    setState(() => _items.insert(0, entry));
    if (_gridMode) {
      _gridKey.currentState?.insertItem(
        0,
        duration: const Duration(milliseconds: 300),
      );
    } else {
      _listKey.currentState?.insertItem(
        0,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  void _removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    setState(() {});
    if (_gridMode) {
      _gridKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovingTile(removed, animation),
        duration: const Duration(milliseconds: 300),
      );
    } else {
      _listKey.currentState?.removeItem(
        index,
        (context, animation) => _buildRemovingTile(removed, animation),
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  Future<void> _clearAll() async {
    while (_items.isNotEmpty && mounted) {
      _removeAt(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  Widget _buildAddingTile(_ShoppingEntry entry, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: _tileCard(entry, removing: false),
    );
  }

  Widget _buildRemovingTile(_ShoppingEntry entry, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: _tileCard(entry, removing: true),
      ),
    );
  }

  Widget _tileCard(_ShoppingEntry entry, {required bool removing}) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(entry.name),
        subtitle: Text(removing ? 'removing...' : entry.note),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _removeAt(_items.indexOf(entry)),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _gridMode = !_gridMode),
            tooltip: _gridMode ? 'Switch to list' : 'Switch to grid',
            icon: Icon(_gridMode ? Icons.view_list : Icons.grid_view),
          ),
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _addItem(),
                    decoration: const InputDecoration(
                      hintText: 'Add an item...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addItem,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('No items in your list yet.'))
                  : _gridMode
                      ? AnimatedGrid(
                          key: _gridKey,
                          initialItemCount: _items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.8,
                          ),
                          itemBuilder: (context, index, animation) =>
                              _buildAddingTile(_items[index], animation),
                        )
                      : AnimatedList(
                          key: _listKey,
                          initialItemCount: _items.length,
                          itemBuilder: (context, index, animation) =>
                              _buildAddingTile(_items[index], animation),
                        ),
            ),
            const SizedBox(height: 8),
            Text(
              _items.isEmpty ? 'List is empty' : '${_items.length} items',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
