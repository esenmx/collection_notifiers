import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

class const _MultiSelect() extends HookWidget {
  @override
  Widget build(BuildContext context) {
    // #region multi-select
    final selected = useSetNotifier<int>();

    ListView(
      children: [
        for (final id in [1, 2, 3])
          CheckboxListTile(
            value: selected.contains(id),
            onChanged: (_) => selected.invert(id),
            title: Text('Item $id'),
          ),
      ],
    );
    // #endregion
    return const SizedBox();
  }
}

class const _Settings() extends HookWidget {
  @override
  Widget build(BuildContext context) {
    // #region settings
    final settings = useMapNotifier<String, Object>({
      'darkMode': false,
      'fontSize': 14,
    });

    // In an event handler:
    if (settings['darkMode'] case final bool dark) {
      settings['darkMode'] = !dark; // notifies — value changed
    }
    settings['fontSize'] = 14; // silent — already 14
    // #endregion
    return const SizedBox();
  }
}

// #region sortable-list
class Todo {
  const new(this.title, {this.priority = 0});

  final String title;
  final int priority;
}

class const TodoBoard({super.key}) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final todos = useListNotifier<Todo>(const [
      Todo('ship it', priority: 2),
      Todo('write docs', priority: 1),
    ]);
    return Column(
      children: [
        TextButton(
          onPressed: () =>
              todos.sort((a, b) => a.priority.compareTo(b.priority)),
          child: const Text('Sort by priority'),
        ),
        Expanded(
          child: ReorderableListView(
            onReorderItem: todos.move,
            children: [
              for (final todo in todos)
                ListTile(key: ObjectKey(todo), title: Text(todo.title)),
            ],
          ),
        ),
      ],
    );
  }
}
// #endregion

class const _Batch() extends HookWidget {
  @override
  Widget build(BuildContext context) {
    // #region batch
    final cart = useListNotifier<String>();

    // In an event handler:
    cart.batch(() {
      cart
        ..removeWhere((item) => item.startsWith('tmp'))
        ..add('checkout');
    });
    cart.assignAll(['apples', 'pears']);
    // #endregion
    return const SizedBox();
  }
}

void invert() {
  // #region invert
  final selected = SetNotifier<int>();
  // v1.x — returned whichever of add()/remove() ran
  // v2.x — true if element was added, false if removed
  final added = selected.invert(1);
  // #endregion
}
