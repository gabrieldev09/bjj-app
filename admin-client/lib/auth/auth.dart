class Auth {
  static final Auth instance = Auth._internal();

  Auth._internal();

  bool get autenticado => true;
}
