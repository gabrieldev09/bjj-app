import 'package:flutter/material.dart';

class EstrelasAnimadasWidget extends StatefulWidget {
  const EstrelasAnimadasWidget({super.key});

  @override
  State<EstrelasAnimadasWidget> createState() => _EstrelasAnimadasWidgetState();
}

class _EstrelasAnimadasWidgetState extends State<EstrelasAnimadasWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _animations = List<Animation<double>>.generate(5, (index) {
      final start = index * 0.2;
      final end = (start + 0.4).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.elasticOut),
        ),
      );
    });

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    while (mounted) {
      await _controller.forward();
      await Future.delayed(const Duration(seconds: 5));

      if (!mounted) {
        return;
      }
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return ScaleTransition(
              scale: _animations[index],
              child: Icon(
                Icons.star,
                color: Colors.amber,
                size: 40.0,
              ),
            );
          },
        );
      }),
    );
  }
}
