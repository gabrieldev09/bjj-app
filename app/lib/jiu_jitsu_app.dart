import 'package:app/observers/navigation.observer.dart';
import 'package:app/pages/splash/splash.page.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/ads/app_open.repository.dart';
import 'package:app/repositories/assinatura/assinatura.repository.dart';
import 'package:app/widgets/states/lifecycle_aware.state.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

// Importa somente o que precisa de main.dart.
//  - handleMessage: trata a mensagem e, se for o caso, navega.
//  - navKey       : chave global do Navigator.
import 'main.dart' show handleMessage, navKey;

class JiuJitsuApp extends StatefulWidget {
  const JiuJitsuApp({super.key});

  @override
  State<JiuJitsuApp> createState() => _JiuJitsuAppState();
}

class _JiuJitsuAppState extends LifecycleAwareState<JiuJitsuApp> {
  @override
  void onResumed() {
    super.onResumed();

    try {
      if (!AdsRepository.instance.inicializado) {
        return;
      }

      if (AdsRepository.instance.canShowAds()) {
        if (AppOpenRepository.instance.isAppOpenAdLoaded) {
          AppOpenRepository.instance.showAppOpenAd();
        } else {
          AppOpenRepository.instance.loadAppOpenAd();
        }
      }
    } catch (e) {
      debugPrint('Error in onResumed: $e');
      // Continue without ads functionality
    }
  }

  @override
  void initState() {
    super.initState();

    _safeInitialization();
  }

  void _safeInitialization() {
    try {
      _initInAppPurchase();
    } catch (e) {
      debugPrint('Error initializing in-app purchase: $e');
    }

    try {
      // Mensagem recebida com o app ABERTO
      FirebaseMessaging.onMessage.listen(
        (msg) => handleMessage(msg, openedApp: false),
      );

      // Usuário tocou na notificação (app em BG)
      FirebaseMessaging.onMessageOpenedApp.listen(
        (msg) => handleMessage(msg, openedApp: true),
      );

      // App lançado a partir de estado "terminado"
      _checkInitialMessage();
    } catch (e) {
      debugPrint('Error setting up Firebase messaging: $e');
      // Continue without messaging functionality
    }
  }

  Future<void> _checkInitialMessage() async {
    try {
      final msg = await FirebaseMessaging.instance.getInitialMessage();
      if (msg != null) handleMessage(msg, openedApp: true);
    } catch (e) {
      debugPrint('Error checking initial message: $e');
      // Continue without initial message handling
    }
  }

  Future<void> _initInAppPurchase() async {
    try {
      await AssinaturaRepository.instance.inicializar();
    } catch (e) {
      debugPrint('Error initializing in-app purchase: $e');
      // Continue without in-app purchase functionality
    }
  }

  @override
  void dispose() {
    try {
      AssinaturaRepository.instance.dispose();
    } catch (e) {
      debugPrint('Error disposing AssinaturaRepository: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navKey, // chave global declarada em main.dart
      debugShowCheckedModeBanner: false,
      theme: _buildFailSafeTheme(),
      navigatorObservers: _buildNavigatorObservers(),
      home: const SplashPage(),
      builder: (context, child) {
        // Error boundary wrapper
        return _ErrorBoundary(child: child);
      },
    );
  }

  ThemeData _buildFailSafeTheme() {
    try {
      return ThemeData(
        useMaterial3: false,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF151612),
        primaryColor: const Color(0xFFB71C1C),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB71C1C),
          secondary: Color(0xFFFF5252),
          surface: Color(0xFF333333),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF222222),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
          titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.redAccent),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFB71C1C),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB71C1C),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error building theme, using fallback: $e');
      return ThemeData.dark();
    }
  }

  List<NavigatorObserver> _buildNavigatorObservers() {
    try {
      return [NavigationObserver()];
    } catch (e) {
      debugPrint('Error creating navigation observer: $e');
      return [];
    }
  }
}

class _ErrorBoundary extends StatelessWidget {
  final Widget? child;

  const _ErrorBoundary({this.child});

  @override
  Widget build(BuildContext context) {
    return child ?? _buildErrorFallback();
  }

  Widget _buildErrorFallback() {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFF151612),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.redAccent,
              ),
              SizedBox(height: 16),
              Text(
                'Erro ao carregar o aplicativo',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Tente reiniciar o aplicativo',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}