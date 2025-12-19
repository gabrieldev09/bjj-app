import 'package:flutter/material.dart';

class EstrelasWidget extends StatelessWidget {
  final double width;

  const EstrelasWidget({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Icon(
          Icons.star,
          color: Colors.amber,
          size: width / 5, // Ajusta o tamanho com base na largura fornecida
        );
      }),
    );
  }
}
