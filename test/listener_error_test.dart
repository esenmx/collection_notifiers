import 'package:checks/checks.dart';
import 'package:collection_notifiers/collection_notifiers.dart';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('with a Flutter binding, a listener error reaches FlutterError.onError '
      'and the mutation returns', () {
    final errors = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exception);
    addTearDown(() => FlutterError.onError = previous);
    final later = VoidListener();
    final n = ListNotifier<int>()
      ..addListener(() => throw StateError('from a listener'))
      ..addListener(later.call)
      ..add(1);

    check(errors).single
        .isA<StateError>()
        .has('message', (e) => e.message)
        .equals('from a listener');
    check(n).deepEquals([1]);
    later.verifyCalledOnce();
    n.dispose();
  });
}
