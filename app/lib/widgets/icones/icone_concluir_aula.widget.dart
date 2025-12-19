import 'package:app/repositories/concluir_aulas.repository.dart';
import 'package:flutter/material.dart';

class IconeConcluirAulaWidget extends StatefulWidget {
  final String idAula;
  final bool concluida;
  final bool reload;

  const IconeConcluirAulaWidget({
    super.key,
    required this.idAula,
    this.concluida = false,
    this.reload = false,
  });

  @override
  State<IconeConcluirAulaWidget> createState() =>
      _IconeConcluirAulaWidgetState();
}

class _IconeConcluirAulaWidgetState extends State<IconeConcluirAulaWidget> {
  bool _concluida = false;

  @override
  void initState() {
    super.initState();
    _concluida = ConcluirAulasRepository.instance.isConcluidaCache(
      widget.idAula,
      defaultValue: widget.concluida,
    );
    if (widget.reload) {
      ConcluirAulasRepository.instance
          .isConcluida(widget.idAula)
          .then((isConcluida) {
            setState(() {
              _concluida = isConcluida;
            });
          })
          .catchError((error) {
            // Tratar erro de verificação de aula
            print("Erro ao verificar se a aula foi concluída: $error");
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _concluida ? Icons.check_circle : Icons.check_circle_outline,
        color: _concluida ? Colors.green : Colors.grey,
      ),
      onPressed: () {
        setState(() {
          _concluida = !_concluida;
          ConcluirAulasRepository.instance.marcarComoConcluida(
            widget.idAula,
            _concluida,
          );

          if (_concluida) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Aula marcada como concluída!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFCCCCCC)),
                ),
                backgroundColor: Color(0xFF222222),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Aula marcada como não concluída.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFCCCCCC)),
                ),
                backgroundColor: Color(0xFF222222),
              ),
            );
          }
        });
      },
    );
  }
}
