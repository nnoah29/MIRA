import 'package:flutter/material.dart';

/// Vocabulaire de mouvement commun : une courbe, quatre durées, un seul test « animations réduites ».
class Motion {
  Motion._();

  static const Curve settle = Cubic(0.16, 1, 0.3, 1);
  static const Curve ease = Curves.easeOut;
  static const Duration hover = Duration(milliseconds: 130);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration calm = Duration(milliseconds: 500);

  /// Vrai quand le système demande moins de mouvement.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Durée à utiliser : nulle si les animations sont réduites.
  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}
