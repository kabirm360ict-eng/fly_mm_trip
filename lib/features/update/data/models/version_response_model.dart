import 'dart:convert';

VersionResponseModel versionResponseModelFromJson(String str) =>
    VersionResponseModel.fromJson(json.decode(str));

String versionResponseModelToJson(VersionResponseModel data) =>
    json.encode(data.toJson());

class VersionResponseModel {
  final bool? success;
  final String? message;
  final String? appName;
  final String? packageName;
  final String? playStoreVersion;
  final String? appStoreVersion;
  final String? microsoftStoreVersion;
  final bool? forceUpdate;
  final bool? isPause;
  final bool? forceUpdateAndroid;
  final bool? forceUpdateIos;
  final bool? pauseAndroid;
  final bool? pauseIos;
  final String? appIcon;
  final String? playStoreLink;
  final String? appStoreLink;
  final dynamic microsoftStoreLink;
  final int? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final dynamic updatedBy;

  VersionResponseModel({
    this.success,
    this.message,
    this.appName,
    this.packageName,
    this.playStoreVersion,
    this.appStoreVersion,
    this.microsoftStoreVersion,
    this.forceUpdate,
    this.isPause,
    this.forceUpdateAndroid,
    this.forceUpdateIos,
    this.pauseAndroid,
    this.pauseIos,
    this.appIcon,
    this.playStoreLink,
    this.appStoreLink,
    this.microsoftStoreLink,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
  });

  factory VersionResponseModel.fromJson(Map<String, dynamic> rawJson) {
    final Map<String, dynamic> json =
        rawJson["data"] is Map<String, dynamic> ? rawJson["data"] : rawJson;

    final bool? forceUpdateVal =
        json["force_update"] is bool ? json["force_update"] : null;
    final bool? isPauseVal =
        json["is_pause"] is bool ? json["is_pause"] : null;

    return VersionResponseModel(
      success: rawJson["success"] is bool ? rawJson["success"] : null,
      message: rawJson["message"]?.toString(),
      appName: json["app_name"]?.toString(),
      packageName: json["package_name"]?.toString(),
      playStoreVersion: json["play_store_version"]?.toString(),
      appStoreVersion: json["app_store_version"]?.toString(),
      microsoftStoreVersion: json["microsoft_store_version"]?.toString(),
      forceUpdate: forceUpdateVal,
      isPause: isPauseVal,
      forceUpdateAndroid: json["force_update_android"] is bool
          ? json["force_update_android"]
          : forceUpdateVal,
      forceUpdateIos: json["force_update_ios"] is bool
          ? json["force_update_ios"]
          : forceUpdateVal,
      pauseAndroid: json["pause_android"] is bool
          ? json["pause_android"]
          : isPauseVal,
      pauseIos:
          json["pause_ios"] is bool ? json["pause_ios"] : isPauseVal,
      appIcon: json["app_icon"]?.toString(),
      playStoreLink: json["play_store_link"]?.toString(),
      appStoreLink: json["app_store_link"]?.toString(),
      microsoftStoreLink: json["microsoft_store_link"],
      id: json["id"] is int
          ? json["id"]
          : int.tryParse(json["id"]?.toString() ?? ''),
      createdAt: json["created_at"] == null
          ? null
          : DateTime.tryParse(json["created_at"].toString()),
      updatedAt: json["updated_at"] == null
          ? null
          : DateTime.tryParse(json["updated_at"].toString()),
      createdBy: json["created_by"]?.toString(),
      updatedBy: json["updated_by"],
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": {
          "app_name": appName,
          "package_name": packageName,
          "play_store_version": playStoreVersion,
          "app_store_version": appStoreVersion,
          "microsoft_store_version": microsoftStoreVersion,
          "force_update": forceUpdate,
          "is_pause": isPause,
          "force_update_android": forceUpdateAndroid,
          "force_update_ios": forceUpdateIos,
          "pause_android": pauseAndroid,
          "pause_ios": pauseIos,
          "app_icon": appIcon,
          "play_store_link": playStoreLink,
          "app_store_link": appStoreLink,
          "microsoft_store_link": microsoftStoreLink,
          "id": id,
          "created_at": createdAt?.toIso8601String(),
          "updated_at": updatedAt?.toIso8601String(),
          "created_by": createdBy,
          "updated_by": updatedBy,
        },
      };
}
