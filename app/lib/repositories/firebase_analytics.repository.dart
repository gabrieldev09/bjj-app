import 'package:firebase_analytics/firebase_analytics.dart';

class FirebaseAnalyticsRepository {
  static final FirebaseAnalyticsRepository instance =
      FirebaseAnalyticsRepository._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  FirebaseAnalyticsRepository._internal();

  void logScreenView(
      {required String screenClass, required String screenName}) {
    _analytics.logScreenView(
      screenClass: screenClass,
      screenName: screenName,
    );
  }

  void logEvent({required String name, Map<String, Object>? parameters}) {
    _analytics.logEvent(name: name, parameters: parameters);
  }

  void setUserProperty({required String name, required String value}) {
    _analytics.setUserProperty(name: name, value: value);
  }

  void logLogin() {
    _analytics.logLogin();
  }
}
