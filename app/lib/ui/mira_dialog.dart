import 'package:flutter/material.dart';

import '../theme/motion.dart';

/// Ouvre une boîte de dialogue avec l'entrée de MIRA : fondu, léger zoom et montée de quelques pixels.
Future<T?> showMiraDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Colors.black54,
  transitionDuration: Motion.of(context, Motion.base),
  pageBuilder: (ctx, _, _) => SafeArea(child: builder(ctx)),
  transitionBuilder: miraDialogTransition,
);

/// Transition d'entrée et de sortie partagée par les boîtes de dialogue.
Widget miraDialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondary,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Motion.settle,
    reverseCurve: Curves.easeIn,
  );
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, .02),
        end: Offset.zero,
      ).animate(curved),
      child: ScaleTransition(
        scale: Tween(begin: .96, end: 1.0).animate(curved),
        child: child,
      ),
    ),
  );
}
