import 'package:app/helpers/login/abrir_login.helper.dart';
import 'package:app/widgets/botoes/botao.widget.dart';
import 'package:dots_indicator/dots_indicator.dart'
    show DotsDecorator, DotsIndicator;
import 'package:flutter/material.dart';

class BoasVindasPage extends StatefulWidget {
  const BoasVindasPage({Key? key}) : super(key: key);

  @override
  State<BoasVindasPage> createState() => _BoasVindasPageState();
}

class _BoasVindasPageState extends State<BoasVindasPage> {
  var _currentPage = 0.0;

  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // PageView com três páginas principais
            SizedBox(
              height: 300,
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page.toDouble();
                  });
                },
                children: [
                  _buildFeaturePage(
                    titulo: 'Aulas em Vídeo',
                    descricao:
                        'Aprenda diversas técnicas com aulas em vídeo de alta qualidade.',
                    asset: 'assets/images/thumb.webp',
                  ),
                  _buildFeaturePage(
                    titulo: 'Posições Detalhadas',
                    descricao:
                        'Explore posições passo a passo, com detalhes para cada etapa.',
                    asset: 'assets/images/thumb2.webp',
                  ),
                  _buildFeaturePage(
                    titulo: 'Conteúdo do Básico ao Avançado',
                    descricao:
                        'Aprenda desde o fundamento até técnicas avançadas para evoluir constantemente.',
                    asset: 'assets/images/thumb3.webp',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: DotsIndicator(
                    dotsCount: 3,
                    position: _currentPage,
                    decorator: const DotsDecorator(color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: BotaoWidget(
                      texto: 'Assistir aulas',
                      onPressed: () async {
                        await _abrirLogin();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirLogin() async {
    await AbrirLoginHelper.of(this).abrir();
  }

  // Método auxiliar para construir cada página do PageView
  Widget _buildFeaturePage({
    required String titulo,
    required String descricao,
    required String asset,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Espaço para a imagem ilustrativa
          Container(
            height: 200,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(asset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  descricao,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
