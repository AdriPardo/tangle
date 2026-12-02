import 'package:flutter/widgets.dart';

import 'package:tangle/progression/player_progress.dart';
import 'package:tangle/services/tangle_services.dart';

/// Provides the save, audio, and seams to every route.
class TangleScope extends InheritedNotifier<PlayerProgress> {
  TangleScope({required this.services, required super.child, super.key})
    : super(notifier: services.progress);

  final TangleServices services;

  static TangleServices of(BuildContext context) {
    final TangleScope? scope = context
        .dependOnInheritedWidgetOfExactType<TangleScope>();
    assert(scope != null, 'TangleScope is missing above this widget');
    return scope!.services;
  }

  static TangleServices? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<TangleScope>()?.services;
  }

  /// Subscribes when the scope is present, and returns null when it is not.
  static TangleServices? watch(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TangleScope>()?.services;
  }
}
