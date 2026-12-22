import 'package:envied/envied.dart';
part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'LIVE_BASE_URL', defaultValue: 'https://test.com/api')
  static const String liveBaseUrl = _Env.liveBaseUrl;

  @EnviedField(varName: 'LOCAL_BASE_URL', defaultValue: 'https://test.com/api')
  static const String localBaseUrl = _Env.localBaseUrl;

  @EnviedField(varName: 'IMAGE_BASE_URL', defaultValue: 'https://test.com/api')
  static const String imageBaseUrl = _Env.imageBaseUrl;

  @EnviedField(varName: 'VERSION_MANAGER_URL', defaultValue: 'https://test.com/api')
  static const String versionManager = _Env.versionManager;

  @EnviedField(varName: 'TURNSTILE_SITE_KEY', defaultValue: '3x00000000000000000000FF')
  static const String turnstileSiteKey = _Env.turnstileSiteKey;

  @EnviedField(varName: 'TURNSTILE_BASE_URL', defaultValue: 'https://flymmtrip.com/')
  static const String turnstileBaseUrl = _Env.turnstileBaseUrl;
}
