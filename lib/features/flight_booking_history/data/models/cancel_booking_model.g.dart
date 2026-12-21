// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelBookingModel _$CancelBookingModelFromJson(Map<String, dynamic> json) =>
    CancelBookingModel(
      success: json['success'] as bool?,
      message: json['message'],
    );

Map<String, dynamic> _$CancelBookingModelToJson(CancelBookingModel instance) =>
    <String, dynamic>{
      'success': ?instance.success,
      'message': ?instance.message,
    };
