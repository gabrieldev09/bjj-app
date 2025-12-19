import 'dart:async';

import 'package:app/helpers/att/att_permission.helper.dart';
import 'package:app/helpers/home/abrir_home.helper.dart';
import 'package:app/repositories/fcm_token.repository.dart';
import 'package:app/widgets/logo/logo.widget.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _hasNavigated = false;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();

    _inicializarApp();
    _setTimeoutFallback();
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _setTimeoutFallback() {
    // Fallback: força navegação após 10 segundos
    _timeoutTimer = Timer(const Duration(seconds: 10), () {
      if (!_hasNavigated && mounted) {
        debugPrint('Splash timeout reached, forcing navigation');
        _forceNavigation();
      }
    });
  }

  Future<void> _waitToBeMounted() async {
    try {
      // Aguarda até que o widget esteja montado com timeout
      int attempts = 0;
      while (!mounted && attempts < 50) {
        // Max 5 segundos
        await Future.delayed(const Duration(milliseconds: 100));
        attempts++;
      }
    } catch (e) {
      debugPrint('Error waiting for mount: $e');
    }
  }

  Future<void> _inicializarApp() async {
    try {
      await _waitToBeMounted();

      if (!mounted) {
        debugPrint('Widget not mounted, skipping initialization');
        return;
      }

      await _startApp();
    } catch (e) {
      debugPrint('Error initializing app: $e');
      _forceNavigation();
    }
  }

  Future<void> _startApp() async {
    try {
      // Solicita permissão ATT antes de qualquer anúncio (apenas iOS 14.5+)
      await _requestATTPermission();
      
      // Registro FCM é não-crítico
      try {
        FcmTokenRepository.instance.registrarNoServidor();
      } catch (e) {
        debugPrint('Error registering FCM token: $e');
        // Continue without FCM
      }

      await _abrirTelaInicialAutenticado();
    } catch (e) {
      debugPrint('Error starting app: $e');
      _forceNavigation();
    }
  }
  
  Future<void> _requestATTPermission() async {
    try {
      debugPrint('Verificando permissão ATT...');
      final hasPermission = await AttPermissionHelper.requestTrackingPermissionIfNeeded();
      debugPrint('Permissão ATT obtida: $hasPermission');
    } catch (e) {
      debugPrint('Erro ao solicitar permissão ATT: $e');
      // Continue mesmo se a permissão ATT falhar
    }
  }

  Future<void> _abrirTelaInicialAutenticado() async {
    try {
      if (_hasNavigated || !mounted) return;

      await AbrirHomeHelper.of(this).abrir();
      _hasNavigated = true;
      _timeoutTimer?.cancel();
    } catch (e) {
      debugPrint('Error opening home: $e');
      _forceNavigation();
    }
  }

  void _forceNavigation() {
    try {
      if (_hasNavigated || !mounted) return;

      _hasNavigated = true;
      _timeoutTimer?.cancel();

      // Navegação de emergência usando Navigator diretamente
      AbrirHomeHelper.of(this).abrir();
    } catch (e) {
      debugPrint('Error in force navigation: $e');
      // Última tentativa com rota básica
      try {
        if (mounted) {
          AbrirHomeHelper.of(this).abrir();
        }
      } catch (e2) {
        debugPrint('Critical navigation error: $e2');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF151612),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [_buildLogoApp()],
            ),
            const SizedBox(height: 50),
            _buildLoadingIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoApp() {
    try {
      return const LogoWidget(size: 300);
    } catch (e) {
      debugPrint('Error building logo: $e');
      return _buildFallbackLogo();
    }
  }

  Widget _buildFallbackLogo() {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        color: const Color(0xFFB71C1C),
        borderRadius: BorderRadius.circular(150),
      ),
      child: const Center(
        child: Text(
          'BJJ',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Column(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Carregando...',
          style: TextStyle(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }
}
