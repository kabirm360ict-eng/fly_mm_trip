import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../data/models/version_response_model.dart';
import '../../data/data_source/version_remote_data_source.dart';

part 'version_event.dart';
part 'version_state.dart';

@injectable
class VersionBloc extends Bloc<VersionEvent, VersionState> {
  bool alreadyCall = false;
  VersionBloc() : super(VersionInitial()) {
    on<GetAppVersion>(_getAppVersion);
  }

  Future<void> _getAppVersion(GetAppVersion event, Emitter<VersionState> emit) async {
    log("alreadyCall: $alreadyCall");
    if (alreadyCall) {
      return;
    }
    final result = await VersionRemoteDataSource.fetchVersion();
    result.fold(
      (failure) {
        if (kDebugMode) {
          debugPrint("GetAppVersion failure: ${failure.message}");
        }
        emit(VersionFailure(failure.message));
      },
      (appVersionModel) {
        alreadyCall = true;
        final platformVersion = _getPlatformVersion(appVersionModel)?.split("+").first;
        debugPrint("AppUrls.currentVersion: ${AppUrls.currentVersion}\n ");
        debugPrint("object platformVersion: $platformVersion");
        if (_getIsPause(appVersionModel) == true) {
          debugPrint("1" * 30);
          emit(AppPausedState());
          return;
        } else if (AppUrls.currentVersion == platformVersion) {
          debugPrint("2" * 30);
          emit(AppRunningState());
          return;
        } else {
          debugPrint("3" * 30);
          if (_getForceUpdate(appVersionModel) == true) {
            debugPrint("4" * 30);
            //?Force update
            emit(
              AppForceUpdateState(url: _getStoreUrl(appVersionModel)),
            );
            return;
          } else {
            debugPrint("5" * 30);
            //?Normal Update
            emit(
              UpdateAvailableState(url: _getStoreUrl(appVersionModel)),
            );
            return;
          }
        }
      },
    );
  }
}

/// Returns the store URL for the current platform.
/// On iOS, only Apple App Store links are allowed (App Store Guideline 2.3.10),
/// so a misconfigured backend can never open a Google Play link on iOS.
String _getStoreUrl(VersionResponseModel appVersionModel) {
  if (Platform.isAndroid) {
    return appVersionModel.playStoreLink ?? '';
  }
  if (Platform.isIOS) {
    final link = appVersionModel.appStoreLink ?? '';
    final host = Uri.tryParse(link)?.host.toLowerCase() ?? '';
    final isAppleLink = host == 'apps.apple.com' || host == 'itunes.apple.com';
    return isAppleLink ? link : '';
  }
  return '';
}

String? _getPlatformVersion(VersionResponseModel appVersionModel) {
  if (Platform.isAndroid) {
    return appVersionModel.playStoreVersion;
  } else if (Platform.isIOS) {
    return appVersionModel.appStoreVersion;
  } else {
    return null;
  }
}

bool? _getIsPause(VersionResponseModel appVersionModel) {
  if (Platform.isAndroid) {
    return appVersionModel.pauseAndroid;
  } else if (Platform.isIOS) {
    return appVersionModel.pauseIos;
  } else {
    return null;
  }
}

bool? _getForceUpdate(VersionResponseModel appVersionModel) {
  if (Platform.isAndroid) {
    return appVersionModel.forceUpdateAndroid;
  } else if (Platform.isIOS) {
    return appVersionModel.forceUpdateIos;
  } else {
    return null;
  }
}
