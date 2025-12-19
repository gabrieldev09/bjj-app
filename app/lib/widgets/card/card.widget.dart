import 'package:flutter/material.dart';

class CardWidget extends StatefulWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? cor;
  final Border? border;

  const CardWidget({
    super.key,
    this.cor,
    required this.child,
    this.padding,
    this.border,
  });

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.cor ?? Color(0xFF333333),
        borderRadius: BorderRadius.circular(12),
        border:
            widget.border ??
            const Border(
              top: BorderSide(width: 1, color: Color(0xFF222222)),
              left: BorderSide(width: 1, color: Color(0xFF222222)),
              right: BorderSide(width: 1, color: Color(0xFF222222)),
              bottom: BorderSide(width: 1, color: Color(0xFF222222)),
            ),
      ),
      padding:
          widget.padding ??
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: widget.child,
    );
  }
}
