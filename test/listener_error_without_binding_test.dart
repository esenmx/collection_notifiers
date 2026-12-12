import 'package:checks/checks.dart';
import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:flutter/foundation.dart' show BindingBase;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/utils.dart';

// Trap: an initialized binding routes listener errors to FlutterError.onError
// for the rest of the isolate, so this file never initializes one.
void main() {
  setUp(() => check(BindingBase.debugBindingType()).isNull);

  group('without a Flutter binding', () {
    test('a listener error throws out of the mutation and skips later '
        'listeners', () {
      final later = VoidListener();
      final n = ListNotifier<int>()
        ..addListener(() => throw StateError('from a listener'))
        ..addListener(later.call);

      check(() => n.add(1))
          .throws<StateError>()
          .has('message', (e) => e.message)
          .equals('from a listener');
      check(n).deepEquals([1]);
      later.verifyNotCalled();
      check(n.dispose).throws<AssertionError>();
    });

    test('dispose() from a listener throws StateError out of the mutation', () {
      final later = VoidListener();
      final n = ListNotifier<int>();
      n
        ..addListener(n.dispose)
        ..addListener(later.call);

      check(() => n.add(1))
          .throws<StateError>()
          .has('message', (e) => e.message)
        ..contains('${n.runtimeType}')
        ..contains('during a notification');
      check(n).deepEquals([1]);
      later.verifyNotCalled();
    });
  });
}
