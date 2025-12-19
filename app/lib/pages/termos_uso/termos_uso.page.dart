import 'package:app/widgets/botoes/botao_fechar.widget.dart';
import 'package:app/widgets/card/card.widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class TermosUsoPage extends StatefulWidget {
  const TermosUsoPage({super.key});

  @override
  State<TermosUsoPage> createState() => _TermosUsoPageState();
}

class _TermosUsoPageState extends State<TermosUsoPage> {
  late Future<TermosUsoModel> _futurePolitica;

  @override
  void initState() {
    super.initState();
    _futurePolitica = _loadPolitica();
  }

  Future<TermosUsoModel> _loadPolitica() async {
    return TermosUsoModel(
      texto: await rootBundle.loadString("assets/termos_uso.md"),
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

  Widget _buildLayout(TermosUsoModel termos) {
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
                  child: MarkdownBody(data: termos.texto ?? ""),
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
      "Termos de Uso",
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
    return FutureBuilder<TermosUsoModel>(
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

class TermosUsoModel {
  String? texto;

  TermosUsoModel({this.texto});
}
