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
}
