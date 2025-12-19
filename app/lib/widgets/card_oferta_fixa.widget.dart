import 'package:app/helpers/oferta_assinatura/abrir_oferta_assinatura.helper.dart';
import 'package:app/repositories/firebase_analytics.repository.dart';
import 'package:flutter/material.dart';

class CardOfertaFixaWidget extends StatefulWidget {
  const CardOfertaFixaWidget({super.key});

  @override
  State<CardOfertaFixaWidget> createState() => _CardOfertaFixaWidgetState();
}

class _CardOfertaFixaWidgetState extends State<CardOfertaFixaWidget> {
  Future<void> _abrirOferta() async {
    FirebaseAnalyticsRepository.instance.logEvent(name: "cliqueOfertaFixa");
    await AbrirOfertaAssinaturaHelper.of(this).abrir();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await _abrirOferta();
      },
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: const Color(0xFF222222),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            const Icon(
              Icons.ad_units, // ícone de troféu/coroa
              color: Colors.amber, // amarelo
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'REMOVA OS ANÚNCIOS',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFCCCCCC),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Aproveite todos os recursos do app sem anúncios.',
                    style: TextStyle(fontSize: 13, color: Color(0xFFCCCCCC)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: () async {
                await _abrirOferta();
              },
              child: const Text('REMOVER'),
            ),
          ],
        ),
      ),
    );
  }
}
