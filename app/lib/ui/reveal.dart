import 'package:flutter/material.dart';

import '../theme/motion.dart';

/// Montre ou masque [child] en déployant sa hauteur avec un fondu, sans saut dans la mise en page.
class Reveal extends StatelessWidget {
  final bool show;
  final Widget child;
  final Duration duration;
  const Reveal({
    super.key,
    required this.show,
    required this.child,
    this.duration = Motion.slow,
  });

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.of(context, duration),
    switchInCurve: Motion.settle,
    switchOutCurve: Curves.easeIn,
    transitionBuilder: (c, a) => SizeTransition(
      sizeFactor: a,
      alignment: Alignment.topCenter,
      child: FadeTransition(opacity: a, child: c),
    ),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      children: [...previous, ?current],
    ),
    child: show
        ? KeyedSubtree(key: const ValueKey('reveal-on'), child: child)
        : const SizedBox.shrink(key: ValueKey('reveal-off')),
  );
}
