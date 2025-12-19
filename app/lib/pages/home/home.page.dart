import 'package:app/helpers/destaques/abrir_ver_destaque.helper.dart';
import 'package:app/helpers/saida_app/abrir_dialogo_confirmacao_saida_app.helper.dart';
import 'package:app/helpers/ver_curso/abrir_ver_curso.helper.dart';
import 'package:app/main.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/ads/app_open.repository.dart';
import 'package:app/repositories/ultimo_curso_visualizado.repository.dart';
import 'package:app/widgets/abas/cursos/curso.dart';
import 'package:app/widgets/abas/destaque/destaque.dart';
import 'package:app/widgets/abas/favoritos/favoritos.dart';
import 'package:app/widgets/abas/meu_aprendizado/meu_aprendizado.dart';
import 'package:app/widgets/abas/pesquisar/pesquisar.dart';
import 'package:app/widgets/ads/cv_anchored_ad.widget.dart';
import 'package:app/widgets/imagem_privada.widget.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Índice para controlar qual aba está selecionada
  int _currentIndex = 0;

  // Lista de abas (cada uma é um widget separado)
  final List<Widget> _tabs = const [
    DestaquesTab(),
    PesquisarTab(),
    MeuAprendizadoTab(),
    FavoritosTab(),
    CursosTab(),
  ];

  @override
  void initState() {
    super.initState();

    if (AdsRepository.instance.inicializado &&
        AdsRepository.instance.canShowAds()) {
      AppOpenRepository.instance.loadAppOpenAd();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (pendingIdAula != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Verifica se há uma aula pendente para abrir
        AbrirVerDestaqueHelper.of(this).abrir(idAula: pendingIdAula!);
        pendingIdAula = null; // Limpa a variável após abrir
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Corpo da página é a aba selecionada no momento
      body: WillPopScope(
        onWillPop: () async {
          if (_currentIndex != 0) {
            setState(() {
              _currentIndex = 0;
            });
            return false;
          }

          final continuarNoApp =
              await AbrirDialogoConfirmacaoSaidaAppHelper.of(this).abrir();

          if (continuarNoApp) {
            return false;
          }

          return true;
        },
        child: SafeArea(
          child: Column(children: [Expanded(child: _tabs[_currentIndex])]),
        ),
      ),

      // Barra inferior com o widget “próxima aula” + BottomNavigationBar
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        // Importante para o Column não ocupar toda a tela
        children: [
          // Widget independente para exibir a “Próxima Aula”
          const NextLessonWidget(),

          if (AdsRepository.instance.canShowAds())
            BjjAnchoredAdWidget(key: ValueKey(_currentIndex)),
          // Barra de navegação com as 5 abas
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed, // Permite mais de 3 itens
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.star),
                label: 'Destaques',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Pesquisar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.play_circle_filled),
                label: 'Estudar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Favoritos',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Cursos'),
            ],
          ),
        ],
      ),
    );
  }
}

class NextLessonWidget extends StatefulWidget {
  const NextLessonWidget({super.key});

  @override
  State<NextLessonWidget> createState() => _NextLessonWidgetState();
}

class _NextLessonWidgetState extends State<NextLessonWidget> {
  late Future<Resultado> _futureResultado;

  @override
  void initState() {
    super.initState();
    _futureResultado = UltimoCursoVisualizadoRepository.instance.buscar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _futureResultado,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData) {
            return _buildLayout(snapshot.requireData);
          }
        }

        return SizedBox.shrink();
      },
    );
  }

  Widget _buildLayout(Resultado resultado) {
    if (!resultado.encontrado) {
      return SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () async {
        await AbrirVerCursoHelper.of(this).abrir(resultado.curso!.id);
      },
      child: Container(
        color: Color(0xFF444444),
        child: Row(
          children: [
            _buildImagemPreviaAula(resultado),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Continuar estudando o curso\n${resultado.curso!.nome}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      await AbrirVerCursoHelper.of(
                        this,
                      ).abrir(resultado.curso!.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    child: const Text('Assistir curso'),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagemPreviaAula(Resultado resultado) {
    return Container(
      width: 110,
      height: 70,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2)),
      child: ImagemPrivadaWidget(
        url: resultado.curso!.urlImagemCapa,
        boxFit: BoxFit.cover,
        alignment: Alignment.centerLeft,
      ),
    );
  }
}
