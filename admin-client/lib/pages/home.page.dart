import 'package:admin/helpers/abrir_login.helper.dart';
import 'package:admin/widgets/auth_notifier.dart';
import 'package:admin/widgets/categorias/categorias.widget.dart';
import 'package:admin/widgets/cursos/cursos.widget.dart';
import 'package:admin/widgets/logo.widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum DashboardPage { overview, cursos, categorias, configuracoes, avancado }

extension DashboardPageExtension on DashboardPage {
  String get title {
    switch (this) {
      case DashboardPage.overview:
        return 'Visão Geral';
      case DashboardPage.cursos:
        return 'Cursos';
      case DashboardPage.categorias:
        return 'Categorias';
      case DashboardPage.configuracoes:
        return 'Configurações';
      case DashboardPage.avancado:
        return 'Avançado';
    }
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DashboardPage _selectedPage = DashboardPage.categorias;

  final Map<DashboardPage, WidgetBuilder> _pageBuilders = {
    DashboardPage.cursos: (_) => const CursosWidget(),
    DashboardPage.categorias: (_) => const CategoriasWidget(),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Menu lateral
          SizedBox(
            width: 250,
            child: ListView(
              children: [
                DrawerHeader(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: const [LogoWidget(size: 100)],
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 15),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Admin',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Páginas
                _buildMenuItem(DashboardPage.categorias),
                _buildMenuItem(DashboardPage.cursos),

                const Divider(),

                // SAIR
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Sair'),
                  onTap: () async {
                    context.read<AuthNotifier>().logout();
                    await AbrirLoginHelper.of(this).abrir();
                  },
                ),
              ],
            ),
          ),

          // Conteúdo principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _pageBuilders[_selectedPage]!(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(DashboardPage page) {
    return ListTile(
      title: Text(page.title),
      selected: _selectedPage == page,
      onTap: () {
        setState(() {
          _selectedPage = page;
        });
      },
    );
  }
}
