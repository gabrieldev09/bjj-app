import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/helpers/att/att_permission.helper.dart';
import 'package:app/repositories/ads/ads.repository.dart';
import 'package:app/repositories/ads/anchored_ad_cache.repository.dart';
import 'package:app/repositories/ads/inline_ad_cache.repository.dart';
import 'package:app/repositories/controle_exibicao_boas_vindas_video.repository.dart';
import 'package:app/repositories/firebase_remote_config.repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'auth/auth.dart';
import 'firebase_options.dart';
import 'helpers/destaques/abrir_ver_destaque.helper.dart';
import 'jiu_jitsu_app.dart';

// ────────────────────────────────────────────────────────────────
// 0.  Id da aula pendente (memória somente-processo)
// ────────────────────────────────────────────────────────────────
String? pendingIdAula; // << NOVO >>

/// Chave de navegação global: usada dentro e fora da árvore de widgets.
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

// ────────────────────────────────────────────────────────────────
// 1. Handler em segundo plano (app totalmente fechado)
// ────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    _handleTap(message.data);
  } catch (e) {
    // Silently handle initialization errors in background
    debugPrint('Background message handler error: $e');
  }
}

// ────────────────────────────────────────────────────────────────
// 2. Notificações locais
// ────────────────────────────────────────────────────────────────
final FlutterLocalNotificationsPlugin _local =
    FlutterLocalNotificationsPlugin();

Future<void> _initLocalNotifications() async {
  try {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _local.initialize(
      const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
      onDidReceiveNotificationResponse: (resp) {
        try {
          if (resp.payload?.isNotEmpty ?? false) {
            final data = Map<String, dynamic>.from(
              jsonDecode(resp.payload!) as Map,
            );
            _handleTap(data);
          }
        } catch (e) {
          debugPrint('Error handling notification response: $e');
        }
      },
    );

    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Notificações Importantes',
      description: 'Canal usado para notificações de alta prioridade',
      importance: Importance.high,
    );

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  } catch (e) {
    debugPrint('Error initializing local notifications: $e');
    // Continue app initialization even if notifications fail
  }
}

// ────────────────────────────────────────────────────────────────
// 3. Tratamento genérico de mensagens do FCM
// ────────────────────────────────────────────────────────────────
void handleMessage(RemoteMessage msg, {required bool openedApp}) {
  try {
    final data = msg.data;

    if (openedApp) _handleTap(data); // push aberto (BG / app morto)

    // Exibir notificação se o app está em 1.º plano
    if (msg.notification != null && msg.notification!.android != null) {
      _local.show(
        msg.hashCode,
        msg.notification!.title,
        msg.notification!.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'Notificações Importantes',
            icon: '@mipmap/ic_launcher',
          ),
        ),
        payload: jsonEncode(data), // payload para o tap callback
      );
    }
  } catch (e) {
    debugPrint('Error handling message: $e');
  }
}

// ────────────────────────────────────────────────────────────────
// 4. Callback único de tap (navegação)
// ────────────────────────────────────────────────────────────────
void _handleTap(Map<String, dynamic> data) {
  try {
    final tipo = data['tipo'];
    final idAula = data['idAula'];

    if (tipo == 'aulaDia' && idAula != null) {
      // App ainda iniciando → guarda em memória para usar depois
      pendingIdAula = idAula.toString();
    }
  } catch (e) {
    debugPrint('Error handling tap: $e');
  }
}

// ────────────────────────────────────────────────────────────────
// 5. Main
// ────────────────────────────────────────────────────────────────
Future<void> main() async {
  runZonedGuarded<Future<void>>(
    () async {
      try {
        WidgetsFlutterBinding.ensureInitialized();

        // Initialize Firebase with error handling
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );

        // Initialize local notifications (non-critical, can fail)
        await _initLocalNotifications();

        // Setup Firebase messaging with error handling
        try {
          FirebaseMessaging.onBackgroundMessage(
            _firebaseMessagingBackgroundHandler,
          );

          FirebaseMessaging.instance.requestPermission().then((v) {
            if (v.authorizationStatus == AuthorizationStatus.authorized) {
              FirebaseMessaging.instance.subscribeToTopic('geral');
            }
          });
        } catch (e) {
          debugPrint('Firebase messaging setup error: $e');
          // Continue without messaging functionality
        }

        // Initialize ads with error handling and ATT compliance
        await _initializeAdsWithATT();

        // Initialize repositories with individual error handling
        await _initializeRepositories();

        // Initialize auth with error handling
        try {
          await Auth.instance.signInOrCreateAnonymous();
        } catch (e) {
          debugPrint('Auth initialization error: $e');
          // Continue with anonymous auth failure
        }

        runApp(const JiuJitsuApp());

        // Setup pending navigation with error handling
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handlePendingNavigation();
        });
      } catch (e) {
        debugPrint('Critical initialization error: $e');
        // Run minimal app even if initialization fails
        runApp(const JiuJitsuApp());
      }
    },
    (error, stack) {
      debugPrint('Unhandled error: $error');
      try {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: false);
      } catch (e) {
        debugPrint('Failed to record error to Crashlytics: $e');
      }
    },
  );
}

Future<void> _initializeAdsWithATT() async {
  try {
    debugPrint('Inicializando anúncios com verificação ATT...');
    
    // No Android, inicializa normalmente
    if (Platform.isAndroid) {
      await _initializeMobileAds();
      return;
    }
    
    // No iOS, verifica se ATT foi solicitado na splash screen
    // Se ainda não foi, aguarda um pouco para dar tempo da splash fazer a solicitação
    final wasRequested = await AttPermissionHelper.wasPermissionRequested();
    if (!wasRequested) {
      debugPrint('ATT ainda não foi solicitado, aguardando...');
      // Aguarda um tempo para a splash screen solicitar ATT
      await Future.delayed(const Duration(milliseconds: 500));
    }
    
    // Verifica se pode rastrear
    final canTrack = await AttPermissionHelper.canTrack();
    debugPrint('Permissão de rastreamento: $canTrack');
    
    // Inicializa ads independentemente da permissão ATT
    // O Google Mobile Ads SDK lida com a privacidade automaticamente
    await _initializeMobileAds();
    
  } catch (e) {
    debugPrint('Erro na inicialização de anúncios com ATT: $e');
    // Continue sem ads em caso de erro
  }
}

Future<void> _initializeMobileAds() async {
  try {
    await MobileAds.instance.initialize();
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        testDeviceIds: [
          if (Platform.isIOS) "7270a71aef45f0fa1a6fae3ce1463467",
          if (Platform.isAndroid) "74D7F1737FA33979F63F3E87A9731964",
        ],
      ),
    );
    debugPrint('Mobile ads inicializados com sucesso');
  } catch (e) {
    debugPrint('Erro na inicialização do Mobile Ads: $e');
    throw e;
  }
}

Future<void> _initializeRepositories() async {
  final repositories = [
    () => FirebaseRemoteConfigRepository.instance.inicializar(),
    () => ControleExibicaoBoasVindasVideoRepository.instance.inicializar(),
    () => AdsRepository.instance.inicializar(),
    () => AnchoredAdCacheRepository.instance.inicializar(),
    () => InlineAdCacheRepository.instance.inicializar(),
  ];

  for (final initRepo in repositories) {
    try {
      await initRepo();
    } catch (e) {
      debugPrint('Repository initialization error: $e');
      // Continue with other repositories
    }
  }
}

void _handlePendingNavigation() {
  try {
    if (pendingIdAula != null && navKey.currentState != null) {
      AbrirVerDestaqueHelper.of(
        navKey.currentState!,
      ).abrir(idAula: pendingIdAula!);
      pendingIdAula = null; // esvazia: já foi consumido
    }
  } catch (e) {
    debugPrint('Error handling pending navigation: $e');
    pendingIdAula = null; // Clear to prevent retry loops
  }
}
