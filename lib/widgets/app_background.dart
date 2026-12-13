import 'package:flutter/material.dart';
import '../app_colors.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool light;

  const AppBackground({super.key, required this.child, this.light = false});

  @override
  Widget build(BuildContext context) {
    final dark = Color.lerp(AppColors.primary, Colors.black, 0.45)!;
    final base = Theme.of(context).colorScheme.surface;
    final decor = (light ? AppColors.primary : Colors.white)
        .withValues(alpha: light ? 0.07 : 0.12);

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: light
                    ? [
                        base,
                        Color.lerp(base, AppColors.primary, 0.14)!,
                      ]
                    : [AppColors.primary, dark],
              ),
            ),
          ),
        ),
        Positioned(top: -60, right: -40, child: _circle(220, decor)),
        Positioned(bottom: -80, left: -60, child: _circle(260, decor)),
        Positioned(
            top: 120,
            left: 24,
            child: Icon(Icons.menu_book_rounded, size: 64, color: decor)),
        Positioned(
            bottom: 140,
            right: 28,
            child: Icon(Icons.school_rounded, size: 84, color: decor)),
        Positioned(
            top: 300,
            right: 60,
            child: Icon(Icons.event_available_rounded, size: 48, color: decor)),
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}