import 'package:package_info_plus/package_info_plus.dart';

class PackageInfoRepository {
  static final PackageInfoRepository instance =
      PackageInfoRepository._internal();

  String _packageName = '';
  String _appVersion = '';
  String _appName = '';

  String get appVersion => _appVersion;

  String get packageName => _packageName;

  String get appName => _appName;

  PackageInfoRepository._internal();

  Future<void> inicializar() async {
    final packageInfo = await PackageInfo.fromPlatform();
    _appVersion = packageInfo.version;
    _packageName = packageInfo.packageName;
    _appName = packageInfo.appName;
  }
}
