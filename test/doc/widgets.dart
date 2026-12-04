import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

// #region use-listenable
class const TodoCount(final ListNotifier<String> todos, {super.key})
    extends HookWidget {
  @override
  Widget build(BuildContext context) {
    useListenable(todos);
    return Text('${todos.length} todos');
  }
}
// #endregion

void valueListenableBuilder() {
  // #region value-listenable-builder
  final todos = ListNotifier<String>(['buy milk']);

  ValueListenableBuilder<List<String>>(
    valueListenable: todos,
    builder: (context, items, _) =>
        Column(children: [for (final t in items) Text(t)]),
  );
  // #endregion
}
