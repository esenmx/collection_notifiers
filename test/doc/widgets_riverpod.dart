import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:material_ui/material_ui.dart';

// #region riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final todosProvider = ChangeNotifierProvider<ListNotifier<String>>((ref) {
  return ListNotifier<String>(['initial']);
});

class const TodoList({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    return Column(children: [for (final t in todos) Text(t)]);
  }
}
// #endregion
