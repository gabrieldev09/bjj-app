import 'dart:ui';

import 'package:app/helpers/abrir_dialogo_confirmacao.helper.dart';
import 'package:app/repositories/ads/interstitial_ad_cache.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:app/widgets/estrelas.widget.dart';
import 'package:app/widgets/estrelas_animadas.widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OfertaAssinaturaPage extends StatefulWidget {
  const OfertaAssinaturaPage({super.key});

  @override
  State<OfertaAssinaturaPage> createState() => _OfertaAssianturaPageState();
}

class _OfertaAssianturaPageState extends State<OfertaAssinaturaPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PopScope(canPop: false, child: _Layout()),
    );
  }
}

class _Layout extends StatefulWidget {
  @override
  State<_Layout> createState() => _LayoutState();
}

class _LayoutState extends State<_Layout> {
  final Plano _planoSemanal = const Plano(
    sku: "bjj_mensal_14_99",
    nome: "Mensal",
    periodicidade: PeriodicidadeEnum.mensal,
    precoOriginal: "R\$ 14,99",
    precoDesconto: "R\$ 14,99",
    melhorValor: true,
    valorAnual: "R\$ 179,88",
  );

  final Plano _planoAnual = const Plano(
    sku: "bjj_anual_149_99",
    nome: "Anual (economize 17%)",
    periodicidade: PeriodicidadeEnum.anual,
    precoOriginal: "R\$ 794,47",
    precoDesconto: "R\$ 149,99",
    melhorValor: false,
    valorAnual: "R\$ 149,99",
  );

  late Plano _planoSelecionado;

  @override
  void initState() {
    super.initState();
    _planoSelecionado = _planoSemanal;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [_buildBotaoFechar()],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: _buildTitulo(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildVantagens(),
                    const SizedBox(height: 5),
                    _buildSelecaoPlano(),
                    const SizedBox(height: 20),
                    _buildTermos(),
                    const SizedBox(height: 10),
                    _buildDepoimentos(),
                    const SizedBox(height: 10),
                    const SizedBox(height: 200),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _buildChamadaParaAcao(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotaoFechar() {
    return GestureDetector(
      onTap: () {
        _fechar();
      },
      child: const SizedBox(width: 40, height: 40, child: Icon(Icons.close)),
    );
  }

  Future<void> _fechar() async {
    final continuar = await AbrirDialogoConfirmacaoHelper.of(this).abrir(
      titulo: "Teste sem compromisso!",
      mensagem:
          "Comece o teste grátis e use todos os recursos do app sem custo por 3 dias. Cancele a qualquer momento.",
      textoBotaoPositivo: "Começar teste grátis",
      textoBotaoNegativo: "Usar o app com anúncios",
    );

    if (continuar) {
      await _assinar();
    } else {
      await InterstitialAdCacheRepository.instance.showInterstitial();
      Navigator.of(context).pop();
    }
  }

  Widget _buildTitulo() {
    return const Text(
      "Aproveite o seu teste grátis do PREMIUM",
      textAlign: TextAlign.start,
      style: TextStyle(
        fontSize: 20,
        color: Color(0xFF222222),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSubtitulo() {
    return const Text(
      "Esta oferta termina em breve!",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        color: Colors.red,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildBeneficios() {
    return const Row(
      children: [
        Expanded(
          child: Text(
            "Benefícios:",
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF222222),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVantagens() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildBeneficios(),
          const SizedBox(height: 8),
          ...[
            _buildVantagem(
              titulo: "Acesso ilimitado a todas as aulas e cursos",
              descricao:
                  'Tenha acesso completo a todos os módulos e vídeos do curso, sem restrições.',
            ),
            _buildVantagem(
              titulo: "Assista onde e quando quiser",
              descricao:
                  'Aulas disponíveis 24 horas por dia, diretamente no seu celular.',
            ),
            _buildVantagem(
              titulo: "Conteúdo exclusivo e atualizado",
              descricao:
                  'Aprenda sem interrupções — aproveite a experiência 100% livre de anúncios.',
            ),
            _buildVantagem(
              titulo: "Novos conteúdos toda semana",
              descricao:
                  'Somente assinantes têm acesso ao conteúdo completo. As aulas não estão disponíveis em nenhum outro lugar.',
            ),
            _buildVantagem(
              titulo: "Sem anúncios",
              descricao:
                  'Receba acesso antecipado a novas técnicas, dicas e atualizações diretamente no app.',
            ),
          ].map(
            (e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: e),
          ),
        ],
      ),
    );
  }

  Widget _buildVantagem({required String titulo, required String descricao}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFF4C9458),
            shape: BoxShape.circle,
          ),
          width: 23,
          height: 23,
          child: const Center(
            child: Icon(Icons.check, color: Colors.white, size: 18),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSelecaoPlano() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  "Selecione seu ciclo de cobrança",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222222),
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF222222), width: 1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              children: [
                _buildOpcaoPlano(_planoSemanal),
                const SizedBox(height: 20),
                _buildOpcaoPlano(_planoAnual),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcaoPlano(Plano plano) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _planoSelecionado = plano;
        });
      },
      child: Column(
        children: [
          if (plano.melhorValor)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [_buildTagMelhorValor()],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              plano.nome,
                              style: TextStyle(
                                fontSize: plano.melhorValor ? 16 : 15,
                                color: Color(0xFF222222),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: Color(0xFF222222),
                                ),
                                children: [
                                  // Texto com o preço antigo com tachado
                                  if (plano.precoOriginal !=
                                      plano.precoDesconto) ...[
                                    // Texto fixo para "3 dias grátis, depois"
                                    const TextSpan(
                                      text: '3 dias grátis, depois ',
                                    ),
                                  ] else
                                    const TextSpan(
                                      text: '3 dias grátis, depois ',
                                    ),
                                  // Texto com o preço com desconto
                                  TextSpan(
                                    text: plano.precoDesconto,
                                    // Se necessário, adicione estilos específicos aqui
                                  ),
                                  // Texto restante da frase com interpolação de valores
                                  TextSpan(
                                    text:
                                        ' por ${plano.periodicidade.getNomeSimples().toLowerCase()}',
                                  ),
                                  // if (plano == _planoSemanal)
                                  //   TextSpan(
                                  //     text:
                                  //         ' (aprox. ${plano.valorAnual} por ano)',
                                  //   ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Theme(
                  data: Theme.of(context).copyWith(
                    unselectedWidgetColor: const Color(
                      0xFF888888,
                    ), // Cor do círculo quando não selecionado
                  ),
                  child: Radio<Plano>(
                    value: plano,
                    groupValue: _planoSelecionado,
                    activeColor: const Color(0xFF4C9458),
                    // Cor do círculo interno (selecionado)
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _planoSelecionado = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagMelhorValor() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF4C9458),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: const Text(
        "Mais barato",
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildDepoimentos() {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                "O que nossos alunos dizem?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF222222),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const EstrelasAnimadasWidget(),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              ...[
                _buildCardDepoimento(
                  nome: "Gabriel L.",
                  comentario:
                      "Treinar com o Funchal me deixou mais técnico, mais objetivo e me ajudou a descobrir o meu estilo de jogo.",
                ),
                _buildCardDepoimento(
                  nome: "Kelvio S.",
                  comentario:
                      "As aulas com o professor Funchal levaram o meu Jiu-Jitsu para outro nível. Hoje eu luto confiante, mesmo contra adversários mais fortes.",
                ),
                _buildCardDepoimento(
                  nome: "Arthur L.",
                  comentario:
                      "As aulas com o professor Lucar Funchal me motivam a dar meu melhor dentro e fora do tatame.",
                ),
              ].expand((element) => [element, const SizedBox(height: 10)]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTermos() {
    String termos = '''
    Após o teste grátis, renovação automática por ${_planoSelecionado.precoDesconto}, cobrado a cada ${_planoSelecionado.periodicidade.getNomeSimples().toLowerCase()}.
    O app funciona sem um assinatura, mas de forma limitada.       
    Cancele a qualquer momento nas configurações do aplicativo ou via Google Play.    
    Todos os pagamentos são processados pelo Google Play, nenhuma informação relacionada ao cartão de crédito ou método de pagamento é compartilhada conosco.            
    
    Em caso de dúvidas, contate-nos através do e-mail contato@buritiapps.com.
    '''.split('\n').map((line) => line.trim()).join('\n');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              termos,
              textAlign: TextAlign.start,
              style: const TextStyle(fontSize: 12, color: Color(0xFF333333)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChamadaParaAcao() {
    return SizedBox(
      height: 150,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            color: Colors.black.withOpacity(0.1), // Cor com transparência
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSubtitulo(),
                const SizedBox(height: 10),
                Row(children: [Expanded(child: _buildBotaoAssinar())]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBotaoAssinar() {
    return Animate(
      onPlay: (controller) => controller.repeat(reverse: true),
      effects: const [
        ScaleEffect(
          delay: Duration(milliseconds: 200),
          duration: Duration(milliseconds: 500),
          begin: Offset(1, 1),
          end: Offset(1.05, 1.05),
        ),
      ],
      child: ElevatedButton(
        onPressed: () async {
          await _assinar();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: const Text(
          "Começar Teste Grátis",
          style: TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _assinar() async {
    await AssinaturaRepository.instance.assinarPlanoComSku(
      _planoSelecionado.sku,
      onSuccess: (data) async {
        await AssinaturaRepository.instance.atualizarAssinatura();

        if (!mounted) {
          return;
        }

        Navigator.pop(context);
      },
      onError: (data) async {
        Map<String, Object> parameters = {
          for (var key in data.keys) key: data[key]?.toString() ?? "null",
        };

        FirebaseAnalyticsRepository.instance.logEvent(
          name: "erro_assinatura",
          parameters: parameters,
        );
        if (kDebugMode) {
          print("LOJA NÃO DISPONÍVEL OU PRODUTO NÃO ENCONTRADO: $data");
        }
        await AssinaturaRepository.instance.atualizarAssinatura();
      },
    );
  }

  Widget _buildCardDepoimento({
    required String nome,
    required String comentario,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCCCCCC), width: 1),
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFotoUsuario(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildNomeUsuario(nome)),
                    _buildEstrelasDepoimento(),
                  ],
                ),
                const SizedBox(height: 5),
                Row(children: [Expanded(child: _buildComentario(comentario))]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFotoUsuario() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFEF),
        border: Border.all(color: const Color(0xFFCCCCCC), width: 1),
        shape: BoxShape.circle,
      ),
      width: 50,
      height: 50,
      child: const Center(
        child: Icon(Icons.person, color: Colors.grey, size: 30),
      ),
    );
  }

  Widget _buildNomeUsuario(String nome) {
    return Text(
      nome,
      style: const TextStyle(
        fontSize: 16,
        color: Color(0xFF333333),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildComentario(String comentario) {
    return Text(
      comentario,
      style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
    );
  }

  Widget _buildEstrelasDepoimento() {
    return const EstrelasWidget(width: 80);
  }
}

class Plano {
  final String sku;
  final String nome;
  final PeriodicidadeEnum periodicidade;
  final String precoOriginal;
  final String precoDesconto;
  final String valorAnual;
  final bool melhorValor;

  const Plano({
    required this.sku,
    required this.nome,
    required this.periodicidade,
    required this.precoOriginal,
    required this.precoDesconto,
    required this.melhorValor,
    required this.valorAnual,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Plano && runtimeType == other.runtimeType && sku == other.sku;

  @override
  int get hashCode => sku.hashCode;
}

enum PeriodicidadeEnum { semanal, mensal, trimestral, anual }

extension Nome on PeriodicidadeEnum {
  String getNome() {
    switch (this) {
      case PeriodicidadeEnum.semanal:
        return 'Semanal';
      case PeriodicidadeEnum.mensal:
        return 'Mensal';
      case PeriodicidadeEnum.trimestral:
        return 'Trimestral';
      case PeriodicidadeEnum.anual:
        return 'Anual';
    }
  }
}

extension NomeSimples on PeriodicidadeEnum {
  String getNomeSimples() {
    switch (this) {
      case PeriodicidadeEnum.semanal:
        return 'Semana';
      case PeriodicidadeEnum.mensal:
        return 'Mês';
      case PeriodicidadeEnum.trimestral:
        return 'Trimestre';
      case PeriodicidadeEnum.anual:
        return 'Ano';
    }
  }
}
