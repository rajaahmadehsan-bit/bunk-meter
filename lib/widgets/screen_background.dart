import 'package:flutter/material.dart';

// A Container that fills the screen with a background image.
// Every screen wraps its body in this widget.
class ScreenBackground extends StatelessWidget {
  final Widget child;
  final String image;
  final Color? overlay;

  const ScreenBackground({
    super.key,
    required this.child,
    required this.image,
    this.overlay, // defaults to a veil that keeps text readable
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final veil =
        overlay ?? (dark ? const Color(0xB3000000) : const Color(0x40FFFFFF));
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(image),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(veil, BlendMode.srcOver),
        ),
      ),
      child: child,
    );
  }
}
