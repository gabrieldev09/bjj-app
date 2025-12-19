import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/jiu_jitsu_app.dart'; // Ajuste o import conforme a estrutura do seu projeto

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Constrói o app e dispara um frame.
    await tester.pumpWidget(const JiuJitsuApp());

    // Verifica se o texto inicial está correto
    expect(find.text('Bem-vindo ao Jiu-Jitsu!'), findsOneWidget);

    // Caso o app tenha um botão para interagir, você pode adicionar mais testes
  });
}
