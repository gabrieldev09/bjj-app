import 'package:app/repositories/favoritos.repository.dart';
import 'package:flutter/material.dart';

class IconeFavoritoWidget extends StatefulWidget {
  final String idAula;
  final bool favorito;
  final bool reload;

  const IconeFavoritoWidget({
    super.key,
    required this.idAula,
    this.favorito = false,
    this.reload = false,
  });

  @override
  State<IconeFavoritoWidget> createState() => _IconeFavoritoWidgetState();
}

class _IconeFavoritoWidgetState extends State<IconeFavoritoWidget> {
  bool _favorito = false;

  @override
  void initState() {
    super.initState();
    _favorito = FavoritosRepository.instance.isFavoritoCache(
      widget.idAula,
      defaultValue: widget.favorito,
    );

    // Opcional: recarrega do backend se solicitado
    if (widget.reload) {
      FavoritosRepository.instance
          .isFavorito(widget.idAula)
          .then((isFavorito) {
            setState(() => _favorito = isFavorito);
          })
          .catchError((error) {
            // Tratar erro de verificação de favorito
            debugPrint('Erro ao verificar se a aula é favorita: $error');
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _favorito ? Icons.favorite : Icons.favorite_border,
        color: _favorito ? Theme.of(context).primaryColor : Colors.grey,
      ),
      onPressed: () {
        setState(() {
          _favorito = !_favorito;
          FavoritosRepository.instance.marcarComoFavorito(
            widget.idAula,
            _favorito,
          );
        });

        // Mostra (ou atualiza) o SnackBar informando a alteração
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: Color(0xFF222222),
              content: Text(
                _favorito
                    ? 'Adicionado aos favoritos'
                    : 'Removido dos favoritos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFCCCCCC),
                  fontWeight: FontWeight.bold,
                ),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
      },
    );
  }
}
