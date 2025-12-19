import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/controle_exibicao_boas_vindas_video.repository.dart';
import 'package:app/widgets/ads/cv_anchored_ad.widget.dart';
import 'package:app/widgets/player/player.widget.dart';
import 'package:flutter/material.dart';

class BoasVindasVideoPage extends StatefulWidget {
  const BoasVindasVideoPage({super.key});

  @override
  State<BoasVindasVideoPage> createState() => _BoasVindasVideoPageState();
}

class _BoasVindasVideoPageState extends State<BoasVindasVideoPage> {
  @override
  void initState() {
    super.initState();
    ControleExibicaoBoasVindasVideoRepository.instance.marcarComoExibido();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Boas-Vindas"),
        centerTitle: true,
        automaticallyImplyLeading: true, // Permite voltar com o botão de voltar
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PlayerWidget(
                videoUrl:
                    ControleExibicaoBoasVindasVideoRepository.instance.urlVideo,
                onFinish: () {
                  Navigator.pop(context);
                },
              ),
            ),
            if (AdsRepository.instance.canShowAds()) BjjAnchoredAdWidget(),
          ],
        ),
      ),
    );
  }
}
