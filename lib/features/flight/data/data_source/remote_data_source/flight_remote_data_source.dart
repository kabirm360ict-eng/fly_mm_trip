import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/constant/app_urls.dart';
import '../../../../../core/network/api_client.dart';
import '../../models/airport_response_model.dart';
import '../../models/airlines_response_model.dart';
import '../../models/flight_search_sse_response_model.dart';
import '../../models/flight_revalidate_response_model.dart';
import '../../models/dream_destination_response_model.dart';
import '../../models/fare_rules_model.dart';
import '../../models/get_country_model.dart';
import '../../models/flight_booking_response_model.dart';
import '../../models/single_dream_destination_model.dart';

@LazySingleton()
class FlightRemoteDataSource {
  final ApiClient _apiClient;

  FlightRemoteDataSource(this._apiClient);

  Future<AirlinesResponseModel> getAirlines({int skip = 0, int limit = 50, String? name, String? code}) async {
    final response = await _apiClient.get(
      url: AppUrls.airlines,
      queryParams: {'skip': skip.toString(), 'limit': limit.toString(), 'name': name, 'code': code},
    );
    return AirlinesResponseModel.fromJson(response);
  }

  Future<AirportResponseModel> getAirports({int skip = 0, int limit = 20, String? name, String? countryId}) async {
    final Map<String, dynamic> queryParams = {'skip': skip.toString(), 'limit': limit.toString()};
    if (name != null && name.trim().isNotEmpty) {
      queryParams['name'] = name.trim();
    }
    if (countryId != null && countryId.trim().isNotEmpty) {
      queryParams['country_id'] = countryId.trim();
    }
    final response = await _apiClient.get(url: AppUrls.airport, queryParams: queryParams);
    return AirportResponseModel.fromJson(response);
  }

  Future<FareRulesModel> getFareRules({required String searchId, required String flightId}) async {
    final response = await _apiClient.get(url: AppUrls.fareRules, queryParams: {'search_id': searchId, 'flight_id': flightId});
    return FareRulesModel.fromJson(response);
  }

  Future<GetCountryModel> getCountries({int skip = 0, int limit = 20, String? name}) async {
    final response = await _apiClient.get(url: AppUrls.country, queryParams: {'skip': skip.toString(), 'limit': limit.toString(), 'name': name});
    return GetCountryModel.fromJson(response);
  }

  Future<List<FlightSearchSseResponseModel>> searchFlight({
    required int tripType,
    required String fromCode,
    required String toCode,
    required DateTime departureDate,
    required DateTime? returnDate,
    required List<Map<String, dynamic>> multiCityLegs,
    required int adults,
    required int children,
    required int infants,
    required String seatClass,
    List<int?>? childAges,
    String? fareType,
  }) async {
    final journeyType = tripType == 0
        ? '1'
        : tripType == 1
        ? '2'
        : '3';

    String formatDate(DateTime date) {
      final y = date.year.toString();
      final m = date.month.toString().padLeft(2, '0');
      final d = date.day.toString().padLeft(2, '0');
      return '$y-$m-${d}T06:00:00';
    }

    final cabinCode = _cabinCodeFromClass(seatClass);

    final List<Map<String, dynamic>> segments = [];

    if (tripType == 0) {
      segments.add({
        'RPH': '1',
        'DepartureDateTime': formatDate(departureDate),
        'OriginLocation': {'LocationCode': fromCode},
        'DestinationLocation': {'LocationCode': toCode},
        'TPA_Extensions': {
          'CabinPref': {'Cabin': cabinCode, 'PreferLevel': 'Preferred'},
        },
      });
    } else if (tripType == 1) {
      segments.add({
        'RPH': '1',
        'DepartureDateTime': formatDate(departureDate),
        'OriginLocation': {'LocationCode': fromCode},
        'DestinationLocation': {'LocationCode': toCode},
        'TPA_Extensions': {
          'CabinPref': {'Cabin': cabinCode, 'PreferLevel': 'Preferred'},
        },
      });
      if (returnDate != null) {
        segments.add({
          'RPH': '2',
          'DepartureDateTime': formatDate(returnDate),
          'OriginLocation': {'LocationCode': toCode},
          'DestinationLocation': {'LocationCode': fromCode},
          'TPA_Extensions': {
            'CabinPref': {'Cabin': cabinCode, 'PreferLevel': 'Preferred'},
          },
        });
      }
    } else {
      for (int i = 0; i < multiCityLegs.length; i++) {
        final leg = multiCityLegs[i];
        final legFromCode = leg['fromCode'] as String? ?? '';
        final legToCode = leg['toCode'] as String? ?? '';
        final legDateStr = leg['departureDate'] as String? ?? '';
        final legDate = DateTime.tryParse(legDateStr) ?? departureDate;
        segments.add({
          'RPH': '${i + 1}',
          'DepartureDateTime': formatDate(legDate),
          'OriginLocation': {'LocationCode': legFromCode},
          'DestinationLocation': {'LocationCode': legToCode},
          'TPA_Extensions': {
            'CabinPref': {'Cabin': cabinCode, 'PreferLevel': 'Preferred'},
          },
        });
      }
    }

    final List<Map<String, dynamic>> passengers = [];

    final normalizedFareType = (fareType ?? '').trim().toLowerCase().replaceAll(' ', '');

    if (normalizedFareType == 'studentfare') {
      passengers.add({'Code': 'STU', 'Quantity': adults});
    } else {
      if (normalizedFareType == 'umrahfare') {
        passengers.add({'Code': 'ADR', 'Quantity': adults});
      } else if (normalizedFareType == 'citizensfare' || normalizedFareType == 'seniorcitizens') {
        passengers.add({'Code': 'SRC', 'Quantity': adults});
      } else {
        if (adults > 0) {
          passengers.add({'Code': 'ADT', 'Quantity': adults});
        }
      }

      if (children > 0) {
        if (childAges != null && childAges.isNotEmpty) {
          final Map<String, int> childCodeCounts = {};
          for (final age in childAges) {
            // If age is null or out of 2-11 range, default to 2
            final validAge = (age == null || age < 2 || age > 11) ? 2 : age;
            final code = 'C${validAge.toString().padLeft(2, '0')}';
            childCodeCounts[code] = (childCodeCounts[code] ?? 0) + 1;
          }
          childCodeCounts.forEach((code, qty) {
            passengers.add({'Code': code, 'Quantity': qty});
          });
        } else {
          // If children count is passed but ages are empty, default them all to C02
          passengers.add({'Code': 'C02', 'Quantity': children});
        }
      }
      if (infants > 0) {
        passengers.add({'Code': 'INF', 'Quantity': infants});
      }
    }

    final response = await _apiClient.get(
      url: AppUrls.searchSse,
      queryParams: {
        'JourneyType': journeyType,
        'OriginDestinationInformation': jsonEncode(segments),
        'PassengerTypeQuantity': jsonEncode(passengers),
      },
    );

    List<FlightSearchSseResponseModel> models = [];
    String? globalSearchId;

    void processFlightJson(Map<String, dynamic> jsonObj) {
      if (jsonObj.containsKey('search_id') && jsonObj['search_id'] != null) {
        globalSearchId = jsonObj['search_id'].toString();
      }

      if (jsonObj.containsKey('flight_id') && jsonObj['flight_id'] != null) {
        if (globalSearchId != null) {
          jsonObj['search_id'] = globalSearchId;
        }
        if (jsonObj['ticket_last_date'] is String && (jsonObj['ticket_last_date'] as String).trim().isEmpty) {
          jsonObj['ticket_last_date'] = null;
        }
        if (jsonObj['fare'] is Map<String, dynamic>) {
          final fare = jsonObj['fare'] as Map<String, dynamic>;
          if (fare['tax_fare'] is List) {
            final list = fare['tax_fare'] as List;
            fare['tax_fare'] = list.whereType<List>().toList();
          }
        }
        models.add(FlightSearchSseResponseModel.fromJson(jsonObj));
      } else {
        if (!jsonObj.containsKey('search_id')) {
          debugPrint(' 🔥 JSON Chunk without flight_id: $jsonObj');
        }
      }
    }

    if (response is String) {
      final lines = const LineSplitter().convert(response);
      for (final rawLine in lines) {
        final line = rawLine.trim();
        if (line.startsWith('data:')) {
          final jsonStr = line.substring(5).trim();
          if (jsonStr.startsWith('{')) {
            try {
              final Map<String, dynamic> jsonObj = jsonDecode(jsonStr);
              processFlightJson(jsonObj);
            } catch (e) {
              debugPrint(' 🔥 JSON Parse Error: $e');
              debugPrint(' 🔥 Failed JSON String: $jsonStr');
            }
          }
        }
      }
    } else if (response is Map<String, dynamic>) {
      processFlightJson(response);
    } else if (response is List) {
      for (final item in response) {
        if (item is Map<String, dynamic>) {
          processFlightJson(item);
        }
      }
    }

    debugPrint(' 🔥 Total Flights Parsed in DataSource: ${models.length}');
    return models;
  }

  String _cabinCodeFromClass(String seatClass) {
    switch (seatClass.trim().toLowerCase()) {
      case 'premium economy':
        return '2';
      case 'business':
        return '3';
      case 'first class':
      case 'first':
        return '4';
      case 'economy':
      default:
        return '1';
    }
  }

  Future<FlightRevalidateResponseModel> revalidateFlight({required String searchId, required String flightId}) async {
    final response = await _apiClient.get(url: AppUrls.revalidateFlight, queryParams: {'search_id': searchId, 'flight_id': flightId});
    if (response is Map<String, dynamic>) {
      if (response['data'] is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>;
        if (data['ticket_last_date'] is String && (data['ticket_last_date'] as String).trim().isEmpty) {
          data['ticket_last_date'] = null;
        }
        if (data['fare'] is Map<String, dynamic>) {
          final fare = data['fare'] as Map<String, dynamic>;
          if (fare['tax_fare'] is List) {
            final list = fare['tax_fare'] as List;
            fare['tax_fare'] = list.whereType<List>().toList();
          }
        }
      }
    }
    return FlightRevalidateResponseModel.fromJson(response);
  }

  Future<DreamDestinationResponseModel> getDreamDestinations() async {
    final response = await _apiClient.get(url: AppUrls.dreamDestination);
    return DreamDestinationResponseModel.fromJson(response);
  }

  Future<SingleDreamDestinationModel> getSingleDreamDestination({required dynamic id}) async {
    final response = await _apiClient.get(url: '${AppUrls.dreamDestination}/$id');
    return SingleDreamDestinationModel.fromJson(response);
  }

  Future<FlightBookingResponseModel> flightBooking({
    required String flightId,
    required String searchId,
    required String passengers,
    String? ssr,
    required String paymentMethod,
    String? emiOption,
    Map<String, String>? files,
  }) async {
    final Map<String, dynamic> body = {'flight_id': flightId, 'search_id': searchId, 'passengers': passengers, 'payment_method': paymentMethod};
    if (ssr != null) {
      body['ssr'] = ssr;
    }
    if (emiOption != null) {
      body['emi_option'] = emiOption;
    }

    final response = await _apiClient.multiPartPost(url: AppUrls.getBookingList, body: body, files: files);
    return FlightBookingResponseModel.fromJson(response);
  }
}
