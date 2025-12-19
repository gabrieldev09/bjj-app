import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttPermissionHelper {
  static const String _attRequestedKey = 'att_permission_requested';
  
  /// Solicita permissão ATT se necessário (apenas iOS 14.5+)
  static Future<bool> requestTrackingPermissionIfNeeded() async {
    try {
      // Apenas solicita no iOS
      if (!Platform.isIOS) {
        return true;
      }

      // Verifica se já foi solicitado anteriormente
      final prefs = await SharedPreferences.getInstance();
      final alreadyRequested = prefs.getBool(_attRequestedKey) ?? false;
      
      if (alreadyRequested) {
        // Se já foi solicitado, apenas verifica o status atual
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        return status == TrackingStatus.authorized;
      }

      // Verifica se o ATT está disponível (iOS 14.5+)
      final trackingStatus = await AppTrackingTransparency.trackingAuthorizationStatus;
      
      // Se ainda não foi determinado, solicita a permissão
      if (trackingStatus == TrackingStatus.notDetermined) {
        debugPrint('Solicitando permissão ATT...');
        
        final status = await AppTrackingTransparency.requestTrackingAuthorization();
        
        // Marca como solicitado
        await prefs.setBool(_attRequestedKey, true);
        
        debugPrint('Permissão ATT resultado: $status');
        return status == TrackingStatus.authorized;
      }
      
      // Se já foi determinado anteriormente, retorna o status
      return trackingStatus == TrackingStatus.authorized;
      
    } catch (e) {
      debugPrint('Erro ao solicitar permissão ATT: $e');
      // Em caso de erro, permite continuar
      return true;
    }
  }
  
  /// Verifica se o usuário pode ser rastreado
  static Future<bool> canTrack() async {
    try {
      if (!Platform.isIOS) {
        return true;
      }
      
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      return status == TrackingStatus.authorized;
    } catch (e) {
      debugPrint('Erro ao verificar status ATT: $e');
      return false;
    }
  }
  
  /// Obtém o status atual da permissão ATT
  static Future<TrackingStatus> getTrackingStatus() async {
    try {
      if (!Platform.isIOS) {
        return TrackingStatus.authorized;
      }
      
      return await AppTrackingTransparency.trackingAuthorizationStatus;
    } catch (e) {
      debugPrint('Erro ao obter status ATT: $e');
      return TrackingStatus.denied;
    }
  }
  
  /// Verifica se a permissão ATT foi solicitada anteriormente
  static Future<bool> wasPermissionRequested() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_attRequestedKey) ?? false;
    } catch (e) {
      debugPrint('Erro ao verificar se ATT foi solicitado: $e');
      return false;
    }
  }
}