import 'package:flutter/material.dart';

class BotaoFecharWidget extends StatelessWidget {
  final double size;
  final VoidCallback onPressed;

  const BotaoFecharWidget({
    super.key,
    required this.size,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        onPressed();
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.close, color: Color(0xFFCCCCCC)),
      ),
    );
  }
}
