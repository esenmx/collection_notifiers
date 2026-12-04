import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

void semantics() {
  // dart format off
  // #region semantics
  final todos = ListNotifier<String>(['buy milk'])
    ..add('walk dog')   // notifies — new element
    ..[0] = 'buy milk'  // silent — same value
    ..[0] = 'buy eggs'  // notifies — value changed
    ..clear()           // notifies — was non-empty
    ..clear();          // silent — already empty

  final tags = SetNotifier<String>({'flutter', 'dart'})
    ..add('rust')     // notifies — new element
    ..add('rust')     // silent — already present
    ..remove('rust')  // notifies — element removed
    ..remove('rust')  // silent — wasn't there
    ..clear()         // notifies — set drained
    ..clear();        // silent — already empty

  final config = MapNotifier<String, int>({'volume': 50})
    ..['volume'] = 75  // notifies — value changed
    ..['volume'] = 75  // silent — same value
    ..['bass'] = 30;   // notifies — new key
  // #endregion
  // dart format on
}
