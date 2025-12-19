// lib/services/auth_service.dart
import 'dart:html' as html; // apenas Web

import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api.admin.bjj-app.xyz',
);

class AuthService {
  static final AuthService _i = AuthService._internal();
  factory AuthService() => _i;
  AuthService._internal() {
    _dio = Dio(BaseOptions(baseUrl: _baseUrl));
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          return handler.next(options);
        },
        onError: (err, handler) {
          if (err.response?.statusCode == 401) {
            logout(); // token expirou
          }
          return handler.next(err);
        },
      ),
    );
    _restoreToken();
  }

  late final Dio _dio;
  String? _token;

  bool get isLoggedIn => _token != null;

  Future<void> login(String user, String pass) async {
    final res = await _dio.post(
      '/auth/login',
      data: {'username': user, 'password': pass},
    );

    _token = res.data['accessToken'] as String;
    html.window.localStorage['jwt'] = _token!;
  }

  void logout() {
    _token = null;
    html.window.localStorage.remove('jwt');
  }

  void _restoreToken() {
    final saved = html.window.localStorage['jwt'];
    if (saved != null && !JwtDecoder.isExpired(saved)) {
      _token = saved;
    } else {
      html.window.localStorage.remove('jwt');
    }
  }

  Dio get client => _dio;
}
