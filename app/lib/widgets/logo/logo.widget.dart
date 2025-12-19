import 'package:flutter/material.dart';

class LogoWidget extends StatelessWidget {
  final double size;

  const LogoWidget({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.3),
        image: const DecorationImage(
          image: AssetImage("assets/images/logo_256.webp"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
