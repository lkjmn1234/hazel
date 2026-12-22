import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Returns a native [CupertinoPageRoute] fullscreen dialog on iOS/mobile and a
/// lightweight, fast, [RepaintBoundary]-backed modal route on Web so opening
/// and closing sheets stays smooth at 60fps even with CJK text.
Route<T> hazelModalRoute<T>({required WidgetBuilder builder}) {
  if (!kIsWeb) {
    return CupertinoPageRoute<T>(
      fullscreenDialog: true,
      builder: builder,
    );
  }

  return PageRouteBuilder<T>(
    fullscreenDialog: true,
    opaque: true,
    transitionDuration: const Duration(milliseconds: 170),
    reverseTransitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (context, animation, secondaryAnimation) =>
        RepaintBoundary(child: builder(context)),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
