enum MotivoSolicitacaoExclusaoEnum {
  erroNoApp,
  appMuitoDificil,
  appMuitoPesado,
  outros,
}

extension Nome on MotivoSolicitacaoExclusaoEnum {
  String getNome() {
    switch (this) {
      case MotivoSolicitacaoExclusaoEnum.erroNoApp:
        return "Erro no app";

      case MotivoSolicitacaoExclusaoEnum.appMuitoDificil:
        return "App muito difícil";

      case MotivoSolicitacaoExclusaoEnum.appMuitoPesado:
        return "App muito pesado";

      case MotivoSolicitacaoExclusaoEnum.outros:
        return "Outros";

      default:
        throw Exception("Unknown enum value: $this");
    }
  }
}

extension Descricao on MotivoSolicitacaoExclusaoEnum {
  String getDescricao() {
    switch (this) {
      case MotivoSolicitacaoExclusaoEnum.erroNoApp:
        return "O app apresenta muitos erros e não consigo usá-lo.";

      case MotivoSolicitacaoExclusaoEnum.appMuitoDificil:
        return "O app é muito difícil de usar e não consigo me adaptar.";

      case MotivoSolicitacaoExclusaoEnum.appMuitoPesado:
        return "O app é muito pesado e não consigo usá-lo no meu celular.";

      case MotivoSolicitacaoExclusaoEnum.outros:
        return "Outros motivos";

      default:
        throw Exception("Unknown enum value: $this");
    }
  }
}

extension ServerValue on MotivoSolicitacaoExclusaoEnum {
  String get serverValue {
    switch (this) {
      case MotivoSolicitacaoExclusaoEnum.erroNoApp:
        return "ERRO_NO_APP";

      case MotivoSolicitacaoExclusaoEnum.appMuitoDificil:
        return "APP_MUITO_DIFICIL";

      case MotivoSolicitacaoExclusaoEnum.appMuitoPesado:
        return "APP_MUITO_PESADO";

      case MotivoSolicitacaoExclusaoEnum.outros:
        return "OUTRO";

      default:
        throw Exception("Unknown enum value: $this");
    }
  }
}
