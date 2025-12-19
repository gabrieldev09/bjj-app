import 'package:app/models/motivo_solicitacao_exclusao.enum.dart';
import 'package:app/server.dart';
import 'package:flutter/foundation.dart';

class UsuarioRepository {
  static final UsuarioRepository instance = UsuarioRepository._internal();

  String? _idSessao;
  List<Map<String, dynamic>> _navecoesPendentesEnvio = [];

  UsuarioRepository._internal();

  Future<void> registrar() async {
    int maximoTentativas = 3;
    int tentativas = 0;

    while (tentativas < maximoTentativas) {
      try {
        await post(urlFor("/usuarios/registrar"));
        return;
      } catch (e) {
        if (kDebugMode) {
          print("Erro ao registrar usuário: $e");
        }
      }

      tentativas++;
    }
  }

  Future<void> cadastroInicial({required String nome, String? email}) async {
    try {
      await post(
        urlFor("/usuarios/cadastro_inicial"),
        data: {"nome": nome, "email": email},
      );
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao realizar cadastro inicial: $e");
      }
    }
  }

  Future<bool> excluirConta({
    required MotivoSolicitacaoExclusaoEnum motivo,
    required String descricao,
  }) async {
    try {
      final resultado = await post(
        urlFor("/contas/solicitar_exclusao"),
        data: {"motivo": motivo.getNome(), "descricao": descricao},
      );

      return resultado.data['sucesso'];
    } catch (e) {
      if (kDebugMode) {
        print("Erro ao excluir conta: $e");
      }

      return false;
    }
  }
}
