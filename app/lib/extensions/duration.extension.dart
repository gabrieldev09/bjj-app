extension Descricao on Duration {
  String get descricao {
    if (inHours > 0) {
      final horas = inHours;
      final minutos = inMinutes.remainder(60).toString().padLeft(2, '0');
      final segundos = inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$horas:$minutos:$segundos';
    } else if (inMinutes > 0) {
      final minutos = inMinutes;
      final segundos = inSeconds.remainder(60);
      if (segundos == 0) {
        return '$minutos ${minutos == 1 ? 'minuto' : 'minutos'}';
      } else {
        return '$minutos:${segundos.toString().padLeft(2, '0')}';
      }
    } else {
      return '$inSeconds ${inSeconds == 1 ? 'segundo' : 'segundos'}';
    }
  }
}
