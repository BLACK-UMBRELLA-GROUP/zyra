import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';

import 'zyra_language_controller.dart';

/// Capture before pushing. The original builder and behavior are retained
/// when its source does not belong to the admitted preview language scope.
WidgetBuilder zyraLanguageRouteBuilder(
  BuildContext sourceContext,
  WidgetBuilder builder,
) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  if (scope == null) return builder;
  final direction = Directionality.of(sourceContext);
  return (_) => zyraCarryLanguage(scope, direction, Builder(builder: builder));
}

RoutePageBuilder zyraLanguagePageBuilder(
  BuildContext sourceContext,
  RoutePageBuilder builder,
) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  if (scope == null) return builder;
  final direction = Directionality.of(sourceContext);
  return (_, animation, secondaryAnimation) => zyraCarryLanguage(
    scope,
    direction,
    Builder(
      builder: (context) => builder(context, animation, secondaryAnimation),
    ),
  );
}

/// Page content and transition chrome both use the source preview direction.
/// Returning an ordinary route outside the scope preserves old app defaults.
MaterialPageRoute<T> zyraLanguageMaterialRoute<T>({
  required BuildContext sourceContext,
  required WidgetBuilder builder,
  RouteSettings? settings,
  bool? requestFocus,
  bool maintainState = true,
  bool fullscreenDialog = false,
  bool allowSnapshotting = true,
  bool barrierDismissible = false,
}) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  if (scope == null) {
    return MaterialPageRoute<T>(
      builder: builder,
      settings: settings,
      requestFocus: requestFocus,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      barrierDismissible: barrierDismissible,
    );
  }
  return _ZyraLanguageMaterialRoute<T>(
    scope: scope,
    direction: Directionality.of(sourceContext),
    builder: zyraLanguageRouteBuilder(sourceContext, builder),
    settings: settings,
    requestFocus: requestFocus,
    maintainState: maintainState,
    fullscreenDialog: fullscreenDialog,
    allowSnapshotting: allowSnapshotting,
    barrierDismissible: barrierDismissible,
  );
}

CupertinoPageRoute<T> zyraLanguageCupertinoRoute<T>({
  required BuildContext sourceContext,
  required WidgetBuilder builder,
  String? title,
  RouteSettings? settings,
  bool? requestFocus,
  bool maintainState = true,
  bool fullscreenDialog = false,
  bool allowSnapshotting = true,
  bool barrierDismissible = false,
}) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  if (scope == null) {
    return CupertinoPageRoute<T>(
      builder: builder,
      title: title,
      settings: settings,
      requestFocus: requestFocus,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      barrierDismissible: barrierDismissible,
    );
  }
  return _ZyraLanguageCupertinoRoute<T>(
    scope: scope,
    direction: Directionality.of(sourceContext),
    builder: zyraLanguageRouteBuilder(sourceContext, builder),
    title: title,
    settings: settings,
    requestFocus: requestFocus,
    maintainState: maintainState,
    fullscreenDialog: fullscreenDialog,
    allowSnapshotting: allowSnapshotting,
    barrierDismissible: barrierDismissible,
  );
}

// Flutter may ask the incoming route to animate the route beneath it. That
// delegated transition is built outside buildTransitions, so capture it too.
DelegatedTransitionBuilder? _languageDelegate(
  ZyraLanguageScope scope,
  TextDirection direction,
  DelegatedTransitionBuilder? delegate,
) => delegate == null
    ? null
    : (context, animation, secondaryAnimation, allowSnapshotting, child) =>
          zyraCarryLanguage(
            scope,
            direction,
            Builder(
              builder: (context) =>
                  delegate(
                    context,
                    animation,
                    secondaryAnimation,
                    allowSnapshotting,
                    child,
                  ) ??
                  child ??
                  const SizedBox.shrink(),
            ),
          );

class _ZyraLanguageMaterialRoute<T> extends MaterialPageRoute<T> {
  _ZyraLanguageMaterialRoute({
    required this.scope,
    required this.direction,
    required super.builder,
    super.settings,
    super.requestFocus,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  }) {
    _scopedDelegate = _languageDelegate(
      scope,
      direction,
      super.delegatedTransition,
    );
  }
  final ZyraLanguageScope scope;
  final TextDirection direction;
  late final DelegatedTransitionBuilder? _scopedDelegate;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _scopedDelegate;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => zyraCarryLanguage(
    scope,
    direction,
    Builder(
      builder: (context) =>
          super.buildTransitions(context, animation, secondaryAnimation, child),
    ),
  );
}

class _ZyraLanguageCupertinoRoute<T> extends CupertinoPageRoute<T> {
  _ZyraLanguageCupertinoRoute({
    required this.scope,
    required this.direction,
    required super.builder,
    super.title,
    super.settings,
    super.requestFocus,
    super.maintainState,
    super.fullscreenDialog,
    super.allowSnapshotting,
    super.barrierDismissible,
  }) {
    _scopedDelegate = _languageDelegate(
      scope,
      direction,
      super.delegatedTransition,
    );
  }
  final ZyraLanguageScope scope;
  final TextDirection direction;
  late final DelegatedTransitionBuilder? _scopedDelegate;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _scopedDelegate;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => zyraCarryLanguage(
    scope,
    direction,
    Builder(
      builder: (context) =>
          super.buildTransitions(context, animation, secondaryAnimation, child),
    ),
  );
}
