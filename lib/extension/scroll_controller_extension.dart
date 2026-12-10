import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

extension ScrollControllerExtension on ScrollController {
  /// Scroll to the top with an animation.
  Future<void> scrollToTop() async {
    if (!hasClients || positions.last.pixels <= 0) return;

    if (positions.last.pixels > 100) positions.last.jumpTo(100);

    await positions.last.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.decelerate,
    );
  }

  bool? get barsVisibility {
    if (positions.isEmpty) return null;
    final pos = positions.last;

    if (pos.maxScrollExtent <= pos.minScrollExtent) {
      return switch (pos.userScrollDirection) {
        ScrollDirection.idle => null,
        ScrollDirection.forward => true,
        ScrollDirection.reverse => false,
      };
    }

    if (pos.pixels <= pos.minScrollExtent) return true;
    if (pos.pixels >= pos.maxScrollExtent) return null;
    return switch (pos.userScrollDirection) {
      ScrollDirection.idle => null,
      ScrollDirection.forward => true,
      ScrollDirection.reverse => false,
    };
  }
}
