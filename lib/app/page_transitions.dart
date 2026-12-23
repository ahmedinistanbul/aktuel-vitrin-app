import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Page transitions that are dropped, not shortened, under Reduce Motion.
///
/// The route still pushes and pops; only the sliding animation is left out, so
/// the next screen appears where the user expects it without movement.
final class VitrinPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates the builder.
  const VitrinPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    return const FadeUpwardsPageTransitionsBuilder().buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
