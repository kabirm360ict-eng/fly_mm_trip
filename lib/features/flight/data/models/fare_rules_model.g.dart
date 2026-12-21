// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fare_rules_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FareRulesModel _$FareRulesModelFromJson(Map<String, dynamic> json) =>
    FareRulesModel(
      success: json['success'] as bool?,
      message: json['message'],
      data: json['data'],
    );

Map<String, dynamic> _$FareRulesModelToJson(FareRulesModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'message': ?instance.message,
      'data': ?instance.data,
    };
