import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';

class SairDoAppPage extends StatefulWidget {
  const SairDoAppPage({super.key});

  @override
  State<SairDoAppPage> createState() => _SairDoAppPageState();
}

class _SairDoAppPageState extends State<SairDoAppPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 20,
                ),
                child: Column(
                  children: [
                    _buidLogoApp(),
                    const SizedBox(height: 15),
                    Row(children: [Expanded(child: _buildTitulo())]),
                    const SizedBox(height: 10),
                    Row(children: [Expanded(child: _buildDescricao())]),
                    const SizedBox(height: 15),
                    Row(
                      children: [Expanded(child: _buildBotaoContinuarNoApp())],
                    ),
                    const SizedBox(height: 15),
                    Row(children: [Expanded(child: _buildBotaoSairDoApp())]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buidLogoApp() {
    return LogoWidget(size: 120);
  }

  Widget _buildNomeApp() {
    return const Text(
      "Jiu-jístu School",
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTitulo() {
    return const Text(
      "Tem certeza que quer sair?",
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildDescricao() {
    return const Text(
      "Você está prestes a sair do app. Deseja continuar ou ficar para explorar mais funcionalidades?",
      style: TextStyle(fontSize: 16),
    );
  }

  Widget _buildBotaoContinuarNoApp() {
    return BotaoWidget(
      texto: "CONTINUAR NO APP",
      icone: const Icon(Icons.arrow_forward, color: Colors.white),

      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      onPressed: () {
        Navigator.of(context).pop(true);
      },
    );
  }

  Widget _buildBotaoSairDoApp() {
    return BotaoWidget(
      texto: "SAIR",
      cor: const Color(0xFF333333),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      onPressed: () {
        Navigator.of(context).pop(false);
      },
    );
  }
}
