import 'dart:io';

import 'package:app/auth/auth.dart';
import 'package:app/helpers/abrir_dialogo_confirmacao.helper.dart';
import 'package:app/helpers/boas_vindas/abrir_boas_vindas_video.helper.dart';
import 'package:app/helpers/exclusao_conta/abrir_exclusao_conta.helper.dart';
import 'package:app/helpers/gerenciar_assinatura/abrir_gerenciar_assinatura.helper.dart';
import 'package:app/helpers/politica_privacidade/abrir_politica_privacidade.helper.dart';
import 'package:app/helpers/splash/abrir_splash.helper.dart';
import 'package:app/helpers/termos_uso/abrir_termos_uso.helper.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:flutter/material.dart';

class ContaTab extends StatefulWidget {
  const ContaTab({super.key});

  @override
  State<ContaTab> createState() => _ContaTabState();
}

class _ContaTabState extends State<ContaTab> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Seção de perfil
            if (!Auth.instance.isAnonymous())
              _buildProfilePhoto(Auth.instance.getUserPictureUrl512() ?? ""),
            const SizedBox(height: 16),
            if (Platform.isAndroid)
              Row(
                children: [
                  Expanded(
                    child: _buildUserName(
                      Auth.instance.isAnonymous()
                          ? "Usuário Anônimo"
                          : Auth.instance.user?.displayName ??
                              "Usuário Anônimo",
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),

            // Botões de ação
            if (AssinaturaRepository.instance.assinaturaAtiva)
              _buildManageSubscriptionButton(
                onPressed: () async {
                  await _abrirGerenciarAssinatura();
                },
              ),

            // Links de Termos de Uso e Política de Privacidade
            _buildFooterLinks(
              onTermosDeUsoPressed: () async {
                await _abrirTermosUso();
              },
              onPoliticaDePrivacidadePressed: () async {
                await _abrirPoliticaPrivacidade();
              },
            ),
            _buildLinkVerVideoBoasVindas(),
            if (Platform.isAndroid)
              _buildExcluirMinhaContaButton(
                onPressed: () async {
                  await _abrirExcluirMinhaConta();
                },
              ),
            if (!Auth.instance.isAnonymous())
              Row(
                children: [
                  Expanded(
                    child: _buildLogoutButton(
                      onPressed: () async {
                        await _sairDoApp();
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirGerenciarAssinatura() async {
    await AbrirGerenciarAssinaturaHelper.of(this).abrir();
  }

  Future<void> _abrirExcluirMinhaConta() async {
    await AbrirExclusaoContaHelper.of(this).abrir();
  }

  Future<void> _abrirTermosUso() async {
    await AbrirTermosUsoHelper.of(this).abrir();
  }

  Future<void> _abrirPoliticaPrivacidade() async {
    await AbrirPoliticaPrivacidadeHelper.of(this).abrir();
  }

  Future<void> _sairDoApp() async {
    final confirmado = await AbrirDialogoConfirmacaoHelper.of(this).abrir(
      titulo: "Atenção",
      mensagem: "Você realmente deseja encerrar a sua sessão?",
      textoBotaoPositivo: "Sim",
      textoBotaoNegativo: "Não",
      corBotaoNegativo: const Color(0xFF4C9458),
      corBotaoPositivo: const Color(0xFFED6A5E),
    );

    if (!confirmado) {
      return;
    }

    await Auth.instance.signOut();

    await AbrirSplashHelper.of(this).abrir();
  }

  /// Widget para exibir a foto de perfil do usuário
  Widget _buildProfilePhoto(String urlFoto) {
    return CircleAvatar(
      radius: 50,
      backgroundImage: NetworkImage(urlFoto),
      // Caso queira um ícone padrão se a foto não estiver disponível:
      // child: Icon(Icons.person, size: 50),
    );
  }

  /// Widget para exibir o nome do usuário
  Widget _buildUserName(String nome) {
    return Text(
      nome,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }

  /// Botão para administrar a assinatura
  Widget _buildManageSubscriptionButton({required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: const Text('Gerenciar Assinatura')),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _buildLinkVerVideoBoasVindas() {
    return TextButton(
      onPressed: () async {
        await AbrirBoasVindasVideoHelper.of(this).abrir();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: const Text('Vídeo de Boas-Vindas')),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _buildExcluirMinhaContaButton({required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: const Text('Excluir Minha Conta')),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  /// Botão para sair da conta
  Widget _buildLogoutButton({required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: const Text('Sair')),
          const SizedBox(width: 10),
          Icon(Icons.logout),
        ],
      ),
    );
  }

  /// Links de Termos de Uso e Política de Privacidade
  Widget _buildFooterLinks({
    required VoidCallback onTermosDeUsoPressed,
    required VoidCallback onPoliticaDePrivacidadePressed,
  }) {
    return Column(
      children: [
        TextButton(
          onPressed: onTermosDeUsoPressed,
          child: Row(
            children: [
              Expanded(child: const Text('Termos de Uso')),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
        TextButton(
          onPressed: onPoliticaDePrivacidadePressed,
          child: Row(
            children: [
              Expanded(child: const Text('Política de Privacidade')),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    );
  }
}
