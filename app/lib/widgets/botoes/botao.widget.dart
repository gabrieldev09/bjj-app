import 'package:flutter/material.dart';

class BotaoWidget extends StatefulWidget {
  final String texto;
  final Function onPressed;
  final Widget? icone;
  final EdgeInsets? padding;
  final Color? cor;

  const BotaoWidget({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icone,
    this.padding,
    this.cor,
  });

  @override
  State<BotaoWidget> createState() => _BotaoWidgetState();
}

class _BotaoWidgetState extends State<BotaoWidget> {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding:
            widget.padding ??
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        backgroundColor: widget.cor ?? Theme.of(context).primaryColor,
        elevation: 0,
      ),
      onPressed: () => widget.onPressed(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icone != null)
            Padding(
              padding: EdgeInsets.only(right: 10, left: 10),
              child: widget.icone!,
            ),
          Text(widget.texto, style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}
