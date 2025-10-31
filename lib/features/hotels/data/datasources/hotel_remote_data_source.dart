import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/services/device_service.dart';
import '../../../../core/error/exceptions.dart';
import '../models/hotel_model.dart';
import '../models/autocomplete_suggestion.dart';

class HotelRemoteDataSource {
  final ApiClient client;
  final DeviceService deviceService;

  HotelRemoteDataSource({required this.client, required this.deviceService});

  /// Autocomplete suggestions
  Future<List<AutocompleteSuggestion>> autocomplete(String input) async {
    final body = {
      "action": "searchAutoComplete",
      "searchAutoComplete": {
        "inputText": input,
        "searchType": [
          "byCity",
          "byState",
          "byCountry",
          "byPropertyName"
        ],
        "limit": 10
      }
    };

    try {
      final visitorToken = await deviceService.getDeviceToken();
      final resp = await client.post(
        '/',
        data: jsonEncode(body),
        headers: {
          'Accept': 'application/json',
          'authtoken': kAuthToken,
          'visitortoken': visitorToken,
          'Content-Type': 'application/json',
        },
      );

      final Map<String, dynamic> decoded = resp.data is Map
          ? Map<String, dynamic>.from(resp.data)
          : jsonDecode(resp.data.toString()) as Map<String, dynamic>;

      final data = decoded['data'] as Map<String, dynamic>?;
      if (data == null) return [];

      final autoCompleteList = data['autoCompleteList'] as Map<String, dynamic>?;
      if (autoCompleteList == null) return [];

    final List<AutocompleteSuggestion> out = [];
    for (final entry in autoCompleteList.entries) {
      final cat = entry.value as Map<String, dynamic>;
      if (cat['present'] != true) continue;
      final List<dynamic> list = cat['listOfResult'] as List<dynamic>? ?? [];
      for (final raw in list) {
        final item = Map<String, dynamic>.from(raw as Map);
        final address = item['address'] as Map<String, dynamic>?;
        final city = address != null ? (address['city']?.toString() ?? '') : '';
        final state = address != null ? (address['state']?.toString() ?? '') : '';
        final country = address != null ? (address['country']?.toString() ?? '') : '';
        final title = (item['valueToDisplay'] ?? item['propertyName'] ?? '').toString();
        final searchArray = item['searchArray'] as Map<String, dynamic>?;
        final type = searchArray != null ? (searchArray['type']?.toString() ?? '') : '';
        final List<String> query = (searchArray != null ? (searchArray['query'] as List<dynamic>? ?? []) : [])
            .map((e) => e.toString())
            .toList();
        out.add(AutocompleteSuggestion(
          title: title,
          city: city,
          state: state,
          country: country,
          searchType: type,
          searchQuery: query,
        ));
      }
    }
      return out;
    } on DioError catch (e) {
      throw ServerException(friendlyNetworkMessage(e));
    } catch (_) {
      throw ServerException('Unable to fetch suggestions right now. Please try again.');
    }
  }

  /// getSearchResultListOfHotels using type/query from autocomplete
  Future<List<HotelModel>> searchByTypeQuery(
    String type,
    List<String> query,
    int rid, {
    required String checkIn,
    required String checkOut,
    required int rooms,
    required int adults,
  }) async {
    final body = {
      "action": "getSearchResultListOfHotels",
      "getSearchResultListOfHotels": {
        "searchCriteria": {
          "checkIn": checkIn,
          "checkOut": checkOut,
          "rooms": rooms,
          "adults": adults,
          "children": 0,
          "searchType": type,
          "searchQuery": query,
          "accommodation": ["all"],
          "arrayOfExcludedSearchType": [],
          "highPrice": "3000000",
          "lowPrice": "0",
          "limit": kPageSize,
          "preloaderList": [],
          "currency": "INR",
          "rid": rid
        }
      }
    };

    try {
      final visitorToken = await deviceService.getDeviceToken();
      final resp = await client.post(
        '',
        data: jsonEncode(body),
        headers: {
          'Accept': 'application/json',
          'authtoken': kAuthToken,
          'visitortoken': visitorToken,
          'Content-Type': 'application/json',
        },
      );

      final Map<String, dynamic> decoded = resp.data is Map
          ? Map<String, dynamic>.from(resp.data)
          : jsonDecode(resp.data.toString()) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>?;
      if (data == null) return [];
      final List<dynamic> hotels = data['arrayOfHotelList'] as List<dynamic>? ?? [];
      return hotels
          .map((e) => HotelModel.fromApiJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on DioError catch (e) {
      throw ServerException(friendlyNetworkMessage(e));
    } catch (_) {
      throw ServerException('Unable to load hotels right now. Please try again.');
    }
  }

  Future<List<HotelModel>> searchHotels(String query, int rid) async {
    final suggestions = await autocomplete(query);
    final flattened = suggestions
        .map((s) => HotelModel(
              id: '',
              name: s.title,
              city: s.city,
              state: s.state,
              country: s.country,
              imageUrl: '',
              price: 0.0,
              roomName: '',
              stars: 0,
            ))
        .toList();

    if (rid >= flattened.length) return [];
    final end = min(flattened.length, rid + kPageSize);
    return flattened.sublist(rid, end);
  }
}
