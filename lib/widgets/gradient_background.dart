import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final Alignment begin;
  final Alignment end;

  const GradientBackground({
    super.key,
    required this.child,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calm subtle gradient using theme colors with low opacity
    final Color c1 = (isDark ? scheme.primary : scheme.primary).withOpacity(isDark ? 0.10 : 0.12);
    final Color c2 = (isDark ? scheme.secondary : scheme.secondary).withOpacity(isDark ? 0.08 : 0.10);
    final Color c3 = (isDark ? scheme.surface : scheme.background).withOpacity(0.0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [c1, c2, c3],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: child,
    );
  }
}
