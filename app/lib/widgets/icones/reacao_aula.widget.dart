// ---------------- widgets/reacao_aula.widget.dart ----------------
import 'package:app/repositories/reacoes.repository.dart';
import 'package:flutter/material.dart';

class ReacaoAulaWidget extends StatefulWidget {
  final String idAula;
  final TipoReacao? reacaoInicial; // opcional, caso venha do servidor junto
  final bool reload; // força consulta REST no init

  const ReacaoAulaWidget({
    super.key,
    required this.idAula,
    this.reacaoInicial,
    this.reload = false,
  });

  @override
  State<ReacaoAulaWidget> createState() => _ReacaoAulaWidgetState();
}

class _ReacaoAulaWidgetState extends State<ReacaoAulaWidget> {
  TipoReacao? _reacao; // null = nenhuma, like ou deslike

  @override
  void initState() {
    super.initState();
    _reacao =
        ReacoesRepository.instance.getReacaoCache(widget.idAula) ??
        widget.reacaoInicial;
    if (widget.reload) {
      ReacoesRepository.instance.carregarReacao(widget.idAula).then((r) {
        setState(() => _reacao = r);
      });
    }
  }

  void _onTap(TipoReacao tipo) {
    setState(() {
      // ao tocar no mesmo ícone, remove reação; senão, alterna
      _reacao = _reacao == tipo ? null : tipo;
      ReacoesRepository.instance.registrarReacao(widget.idAula, _reacao);
    });
  }

  @override
  Widget build(BuildContext context) {
    // cores simples; ajuste como preferir
    const corLike = Colors.green;
    const corDeslike = Colors.red;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            Icons.thumb_up,
            color: _reacao == TipoReacao.like ? corLike : Colors.grey,
          ),
          onPressed: () => _onTap(TipoReacao.like),
          tooltip: 'Curtir',
        ),
        IconButton(
          icon: Icon(
            Icons.thumb_down,
            color: _reacao == TipoReacao.deslike ? corDeslike : Colors.grey,
          ),
          onPressed: () => _onTap(TipoReacao.deslike),
          tooltip: 'Não curtir',
        ),
      ],
    );
  }
}
