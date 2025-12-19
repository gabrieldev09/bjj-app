import 'dart:io';

import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class PoliticaPrivacidadePage extends StatefulWidget {
  const PoliticaPrivacidadePage({super.key});

  @override
  State<PoliticaPrivacidadePage> createState() =>
      _PoliticaPrivacidadePageState();
}

class _PoliticaPrivacidadePageState extends State<PoliticaPrivacidadePage> {
  late Future<PoliticaPrivacidadeModel> _futurePolitica;

  @override
  void initState() {
    super.initState();
    _futurePolitica = _loadPolitica();
  }

  Future<PoliticaPrivacidadeModel> _loadPolitica() async {
    if (Platform.isAndroid) {
      return PoliticaPrivacidadeModel(
        texto: await rootBundle.loadString("assets/politica_privacidade.md"),
      );
    }

    if (Platform.isIOS) {
      return PoliticaPrivacidadeModel(
        texto: await rootBundle.loadString(
          "assets/politica_privacidade_ios.md",
        ),
      );
    }

    return PoliticaPrivacidadeModel(
      texto: await rootBundle.loadString("assets/politica_privacidade.md"),
    );
  }

  Widget _buildLoading() {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [CircularProgressIndicator()],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayout(PoliticaPrivacidadeModel politicaPrivacidade) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                child: _buildLinha1Cabecalho(),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: CardWidget(
                  cor: Colors.transparent,
                  child: MarkdownBody(data: politicaPrivacidade.texto ?? ""),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinha1Cabecalho() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(child: _buildTitulo()),
          const SizedBox(width: 10),
          _buildBotaoFechar(),
        ],
      ),
    );
  }

  Widget _buildTitulo() {
    return Text(
      "Política de Privacidade",
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildBotaoFechar() {
    return BotaoFecharWidget(
      size: 30,
      onPressed: () async {
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PoliticaPrivacidadeModel>(
      future: _futurePolitica,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return _buildLayout(snapshot.requireData);
        } else {
          return _buildLoading();
        }
      },
    );
  }
}

class PoliticaPrivacidadeModel {
  String? texto;

  PoliticaPrivacidadeModel({this.texto});
}
