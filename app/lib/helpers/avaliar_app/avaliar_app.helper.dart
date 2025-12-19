import 'package:in_app_review/in_app_review.dart';

class AvaliarAppHelper {
  static final AvaliarAppHelper instance = AvaliarAppHelper._internal();

  static final InAppReview _inAppReview = InAppReview.instance;

  AvaliarAppHelper._internal();

  /// Solicita avaliação in-app do Google Play
  /// Retorna true se a solicitação foi feita com sucesso
  Future<bool> requestReview() async {
    try {
      // Verifica se o in-app review está disponível
      if (await _inAppReview.isAvailable()) {
        // Solicita o review
        _inAppReview.requestReview();
        return true;
      } else {
        print('In-app review não está disponível neste dispositivo');
        return false;
      }
    } catch (e) {
      print('Erro ao solicitar review: $e');
      return false;
    }
  }
}
