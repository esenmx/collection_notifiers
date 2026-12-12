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

    test('a dispose() that fails in debug leaves the notifier as it was', () {
      final later = VoidListener();
      var thrown = false;
      final n = ListNotifier<int>()
        ..addListener(() {
          if (thrown) return;
          thrown = true;
          throw StateError('from a listener');
        })
        ..addListener(later.call);

      check(() => n.add(1)).throws<StateError>();
      check(n.dispose).throws<AssertionError>();

      n.add(2);
      check(n).deepEquals([1, 2]);
      later.called(1);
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
