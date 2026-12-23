# Changelog

## 4.0.4 - 2026-12-23

### Changed

- The notifiers take `ChangeNotifier`, `ValueListenable` and `VoidCallback`
  straight from `package:listen` (`listen: ^1.0.1`), the pure-Dart package
  Flutter 3.50 re-exports them from; the types are the same.
- The code samples in the API docs and `doc/recipes.md` declare their classes
  with primary constructors, as the README and the agent skill already do.

### Fixed

- Without a Flutter binding, a debug `dispose()` that throws `AssertionError`
  after a listener error no longer leaves the notifier half-disposed (refusing
  every call while its listeners stay attached); it leaves the notifier as it
  was.

## 4.0.3 - 2026-12-12

### Changed

- Requires Dart 3.14 (was 3.13) and Flutter 3.50 (was 3.47).

### Fixed

- The docs no longer promise that an error thrown by a listener, such as
  `dispose()` from a listener, always reaches `FlutterError.onError`. On Flutter
  3.50 and later, that holds only once a Flutter binding is initialized (a
  running app, `testWidgets`). Without one (a plain `test()`, code before
  `runApp`), the error propagates out of the mutation, the remaining listeners
  are skipped, and in debug builds a later `dispose()` throws `AssertionError`.

## 4.0.2 - 2026-11-27

### Changed

- Shortened the README, moved detailed guides into `doc/`, and added a
  lossless animated demo (`doc/demo.webp`).

## 4.0.1 - 2026-11-26

### Changed

- The agent skill is shorter: one hook table lists each hook's main operations,
  a single example replaces the per-hook snippets, and "When not to use" folds
  into the rules. It also says that a notifier you construct is yours to
  dispose, and that a listener must defer disposing its own notifier.

## 4.0.0 - 2026-11-20

### Breaking

- BREAKING: `dispose()` during a notification throws `StateError` in every build
  mode and leaves the notifier alive. From a listener, `ChangeNotifier` reports
  it through `FlutterError.onError` and the mutation that notified returns
  normally, so a listener that disposes its own notifier must defer the call.
  Before, debug builds reported an `AssertionError`, kept notifying and left the
  notifier unusable with its listeners still attached; release builds disposed
  it, skipped the remaining listeners and reported a `RangeError`.

- BREAKING: `ListNotifier.shuffle` notifies only when the resulting order
  differs by `==`. Before, it always notified on `length > 1`, including
  `[1, 1].shuffle()`. A shuffle that keeps the order, or only swaps
  equal-but-distinct elements, is now silent, so don't use it to force a
  rebuild.

### Fixed

- `batch` accepts a body typed `Never Function()`, so a body that always throws
  runs and its error reaches the caller. Before, it threw `ArgumentError` ("must
  be synchronous") without running the body. An `async` body that only throws is
  still rejected.
- `ListNotifier.insertAll` copies `iterable` eagerly (`List<E>.of`), like
  `replaceRange` and `setAll`, so inserting a live view of the notifier
  (`getRange`, `cast`) no longer writes wrong elements or leaves `null` holes,
  and a failing iterable changes nothing. This replaces the 3.0.0
  `ConcurrentModificationError` on inserting the notifier itself at `index > 0`:
  it now inserts a copy.
- The README and the agent skill state that `batch(() => load())` runs `load`
  and throws after it returns, rather than before anything changes.
- README: Quick start imports `package:material_ui/material_ui.dart` instead
  of the deprecated `package:flutter/material.dart`, and the install line adds
  `material_ui`.

## 3.0.1 - 2026-10-16

### Changed

- The README opens with what the package does, why to use it and a short
  example. Every Dart sample in the README and the agent skill is analyzed with
  the package's lints and fits pub.dev without scrolling sideways.
- The README install line adds `flutter_hooks`, which the hooks need.

## 3.0.0 - 2026-10-15

### Breaking

- Using a disposed notifier throws `StateError`
  (`'<Type> used after dispose()'`) in every build mode, before any change:
  every mutator, `batch`, `notifyListeners`, `addListener`, and a second
  `dispose()`. Before, only debug builds failed (`FlutterError`); release builds
  applied the mutation and notified nobody. Reads and `removeListener` still
  work.
- `ListNotifier`, `SetNotifier`, `MapNotifier` and `QueueNotifier` are `final`
  classes: they can no longer be extended or implemented outside the package, so
  adding members stops being a breaking change. Migration: wrap a notifier in
  your own class instead of subclassing it, and use a real notifier instead of
  an `implements` fake in tests.
- `batch` with an `async` body throws `ArgumentError` in every build mode,
  without running it. A body that returns a `Future` at runtime despite a
  non-`Future` type throws `ArgumentError` after it returns, once its
  synchronous changes have been notified. Before, only a debug assert caught it,
  after the body ran; release builds notified each change made after the first
  `await` separately.

### Changed

- The constructor docs (and README) state that `MapNotifier` / `SetNotifier`
  copy their base like `Map.of` / `Set.of`: they always store a `LinkedHashMap`
  / `LinkedHashSet`, so a `SplayTreeMap`'s sort order or an identity set's
  equality is not kept. Behaviour is unchanged.

### Fixed

- `ListNotifier.replaceRange` copies `newContents` eagerly (`List<E>.of`) so
  passing the notifier itself or a sub-range view (`getRange`, `sublist`,
  `where`) does not corrupt elements or throw `ConcurrentModificationError`.
- `ListNotifier.setAll` copies `iterable` eagerly and validates bounds before
  mutating, matching `List.setAll` on self-aliasing, views, and out-of-bounds
  calls.
- `ListNotifier.insertAll` at `index > 0` with `iterable` aliasing the notifier
  itself throws `ConcurrentModificationError` before mutating, matching
  `addAll`.
- `batch()` skips its `finally` notification if the callback disposes the
  notifier.
- `SetNotifier.invert` performs a single hash-set lookup (`super.remove`)
  instead of `contains` followed by `remove`/`add`.

## 2.4.0 - 2026-10-04

### Added

- `batch(body)` on every notifier: one notification per batch, silent when no
  inner call changed anything.
- `assignAll(...)` on every notifier: replaces the contents with one
  notification, silent when equal.
- `ListNotifier.move(from, to)`: always moves the element; notifies once, or not
  at all when the contents are unchanged by `==`. Use it as
  `ReorderableListView(onReorderItem: list.move)`.
- Notifiers report their creation to `FlutterMemoryAllocations`, so leak_tracker
  sees notifiers that are never listened to.

### Changed

- Requires Dart 3.13 / Flutter 3.47 (was Dart 3.10).
- **Behaviour change:** `ListNotifier` `[]=` / `first=` / `last=` and
  `MapNotifier` `[]=` always store the new value and notify only when
  `old != new`. An equal-but-distinct value (id-only `==`, `-0.0` over `0.0`)
  was silently dropped; this reverses the 2.0.2 "no write-back" change.
- Mutating a disposed notifier fails in debug mode before the mutation,
  including no-op calls.
- `ListNotifier.sort` is silent when the list is already sorted.
- The agent skill moved to `skills/collection-notifiers-usage/` (was
  `skills/flutter-collection-notifiers/`), so
  `dart run skills@ get --package collection_notifiers --all` installs it.

### Fixed

- `ListNotifier.insertAll` and `QueueNotifier.addAll` notify for lazy iterables
  that empty themselves while being added.
- Lazy iterables are read once in `addAll`, `insertAll`, `replaceRange` and
  `QueueNotifier.addAll`.
- `MapNotifier.update` notifies when `ifAbsent` adds a `null` value.
- `ListNotifier.setRange` rejects a negative `skipCount` with a `RangeError`,
  like `List`.
- Bulk mutators notify when a callback or iterable throws after a partial
  change.
- `cast()` views (and `retype()` from `package:collection`) notify when mutated.
- `ListNotifier.addAll` with the notifier itself throws
  `ConcurrentModificationError` before changing anything, like `List`; it used
  to append one element and notify first.
- Example: the ValueListenableBuilder panels refresh their buttons, and Map "Add
  item" always adds a row.
- Docs: `addEntries` is no longer described as length-only, hook `keys` is
  documented, the Riverpod 3 snippet imports `flutter_riverpod.dart` and
  `legacy.dart`, and every snippet compiles.

### Removed

- `homepage` and `documentation` from `pubspec.yaml`.
- The Codecov badge and `codecov.yml`.
- `SECURITY.md` (no private vulnerability-report channel).

## 2.3.1

- fix: enforced transactional boundaries for `ListNotifier.setAll` and
  `ListNotifier.setRange` by verifying target lengths before executing in-place
  mutations.
- fix: wrapped `MapNotifier.updateAll` iteration in a `try/finally` block to
  guarantee `notifyListeners` fires even if the user-provided update callback
  throws midway.

## 2.3.0

- feat: added optional `keys` dependency array to all hooks (`useListNotifier`,
  `useMapNotifier`, `useSetNotifier`, `useQueueNotifier`) for keys-based state
  resets without unmounting the host widget.
- feat: overrode `notifyListeners` as public on all notifiers to support manual
  UI updates on deep/in-place collection mutations.
- fix: fixed `MapNotifier.addEntries` silent update bug by checking
  entry-by-entry for key addition or value modification.
- perf: optimized range updates in `ListNotifier.setAll`, `setRange`, and
  `replaceRange` to compare in-place and only notify on actual content changes.
- docs: README rewritten for pith and consistency with sibling packages
  (`fluiver`, `rand`). Removed decorative emojis and marketing voice;
  restructured into per-concern sections with a pitfalls table.

## 2.2.0

- feat: ship dedicated `flutter_hooks` hooks for every notifier —
  `useListNotifier`, `useSetNotifier`, `useMapNotifier`, `useQueueNotifier`.
  Each owns the lifecycle: creates on first build, disposes on unmount, rebuilds
  the host widget on every mutation.
- feat: `flutter_hooks` is now a runtime dependency.
- docs: agent skill at `skills/flutter-collection-notifiers/SKILL.md` replaces
  the old `rules/collection_notifiers.md`.
- docs: stronger "hooks recommended" framing in the library dartdoc;
  method-level notes on `ListNotifier.sort`/`shuffle` (always notify when
  `length > 1`) and `MapNotifier.addEntries` (length-only check).
- docs: shallow-copy semantics called out on every notifier constructor.
- example: each tab now shows a hooks panel (`useXNotifier`, self-contained)
  alongside the externally-owned `ValueListenableBuilder` panel.
- test: widget tests for all four hooks covering single-instance reuse,
  dispose-on-unmount, rebuild-on-mutation, and one-time `initial` semantics.

## 2.1.0

- feat: `ListNotifier` now notifies listeners for the `length=`, `first=`, and
  `last=` setters. Previously these inherited from `DelegatingList` and mutated
  silently. If you depend on silence here, audit call sites.

## 2.0.2 (not published)

- fix: `ListNotifier.fillRange` now runs `RangeError.checkValidRange` before the
  `fillValue` cast and short-circuits on empty ranges, so an empty no-op call no
  longer crashes when `fillValue` is omitted.
- fix: `MapNotifier.addAll` no longer skips notification when a new key is added
  with a `null` value (false-negative on `super[key] != value` for absent keys
  with null defaults).
- fix: `ListNotifier.operator []=` and `MapNotifier.operator []=` no longer
  write the same value back when the value is unchanged.
- fix: `MapNotifier.putIfAbsent` returns the value from the underlying
  `putIfAbsent` call instead of re-reading via `super[key]!`.
- test: expanded coverage with dispose semantics, `removeListener`, re-entrant
  listener mutation, null-element handling, and `ValueListenableBuilder` rebuild
  integration.
- chore: added `issue_tracker` to `pubspec.yaml`.

## 2.0.1

- docs: Promoted `flutter_hooks` as the recommended pattern.
- docs: Fixed version migration documentation and cleaned up README.

## 2.0.0

- **Breaking:** `SetNotifier.invert()` now returns `true` when added, `false`
  when removed.
- fix: `QueueNotifier.add()` not triggering notifications.
- fix: `ListNotifier` notification logic for `replaceRange()` and `setRange()`.
- docs: Enhanced example app and test suite.
- chore: Dart 3 upgrade and lint updates.

## 1.1.0

- Dart 3 upgrade
- Removed dependency constraints
- Updated lints with code reformat

## 1.0.5

- `MapNotifier.addAll` length-based comparison fix
- `MapNotifier`, `ListNotifier` operators improvements
- Support for wider range of dependencies

## 1.0.4

- `SetNotifier.invert(element)` method added

## 1.0.3

- improved docs
- version bumps
- simplified example

## 1.0.2

- `length` based `MapNotifier.addAll/addEntries()` check
- test improvements

## 1.0.1

- Better null value handling in `MapNotifier`
- Diff calculation in `SetNotifier`'s batch operations now `length` based

## 1.0.0+1

- Doc and CI improvements

## 1.0.0

- Initial Release with `Set`, `Map`, `List` and `Queue` support
