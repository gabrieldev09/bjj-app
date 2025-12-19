import 'package:app/dialogs/processando.dialog.dart';
import 'package:app/pages/aulas/assistir_aula.page.dart';
import 'package:app/repositories/ads/interstitial_ad_cache.repository.dart';
import 'package:app/repositories/ads/rewarded_ad_cache.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:flutter/material.dart';

class AbrirAssistirAulaHelper {
  final State state;

  AbrirAssistirAulaHelper._internal(this.state);

  factory AbrirAssistirAulaHelper.of(State state) {
    return AbrirAssistirAulaHelper._internal(state);
  }

  Future<void> abrir({required String idAula}) async {
    if (!AssinaturaRepository.instance.assinaturaAtiva) {
      final dialog = ProcessandoDialog.basico(
        state: state,
        textoTitulo: "A aula vai ser exibida depois do anúncio.",
      );
      dialog.show();
      final loaded = await RewardedAdCacheRepository.instance.load();
      dialog.hide();
      if (loaded) {
        final liberado =
            await RewardedAdCacheRepository.instance.showRewarded();

        if (!liberado) {
          return;
        }
      } else {
        final interstitialLoaded =
            await InterstitialAdCacheRepository.instance.load();

        if (interstitialLoaded) {
          await InterstitialAdCacheRepository.instance.showInterstitial();
        }
      }
    }

    await Navigator.push(
      state.context,
      MaterialPageRoute(builder: (context) => AssistirAulaPage(idAula: idAula)),
    );
  }
}
