// lib/state/auth_notifier.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthNotifier extends ChangeNotifier {
  final _auth = AuthService();

  bool get logged => _auth.isLoggedIn;

  Future<void> login(String u, String p) async {
    await _auth.login(u, p);
    notifyListeners();
  }

  void logout() {
    _auth.logout();
    notifyListeners();
  }

  Dio get dio => _auth.client;
}
