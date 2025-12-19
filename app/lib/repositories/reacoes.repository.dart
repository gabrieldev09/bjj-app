import 'package:app/server.dart';

enum TipoReacao { like, deslike }

extension TipoReacaoExtension on TipoReacao {
  String get nameBackend => this == TipoReacao.like ? "LIKE" : "DESLIKE";
}

TipoReacao? parseReacao(String? tipo) {
  if (tipo == null) return null;
  switch (tipo) {
    case "LIKE":
      return TipoReacao.like;
    case "DESLIKE":
      return TipoReacao.deslike;
    default:
      return null; // ou lance uma exceção se preferir
  }
}

class ReacoesRepository {
  static final ReacoesRepository instance = ReacoesRepository._internal();
  ReacoesRepository._internal();

  /// Cache: <idAula, TipoReacao?>  (null = sem reação)
  final Map<String, TipoReacao?> _cache = {};

  TipoReacao? getReacaoCache(String idAula) => _cache[idAula];

  Future<TipoReacao?> carregarReacao(String idAula) async {
    // GET /aulas/{idAula}/reacoes  (implemente no backend se precisar)
    try {
      final resp = await get(urlFor("/aulas/$idAula/reacoes"));
      final String? tipo = resp.data['reacao']; // "LIKE" | "DESLIKE" | null
      final reacao =
          tipo == null
              ? null
              : (tipo == "LIKE" ? TipoReacao.like : TipoReacao.deslike);
      _cache[idAula] = reacao;
      return reacao;
    } catch (e) {
      print("Erro ao carregar reação: $e");
      return null;
    }
  }

  Future<void> registrarReacao(String idAula, TipoReacao? novaReacao) async {
    // null significa remover reação ⇒ você pode criar /remover no backend
    try {
      _cache[idAula] = novaReacao;
      if (novaReacao == null) {
        await post(urlFor("/aulas/$idAula/reacoes/REMOVER"));
      } else {
        await post(urlFor("/aulas/$idAula/reacoes/${novaReacao.nameBackend}"));
      }
    } catch (e) {
      print("Erro ao registrar reação: $e");
    }
  }
}
