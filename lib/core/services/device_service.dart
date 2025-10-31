import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../utils/constants.dart';
import '../error/exceptions.dart';

class DeviceService {
  static const String _deviceTokenKey = 'kDeviceToken';

  final SharedPreferences sharedPreferences;
  final ApiClient apiClient;

  DeviceService({required this.sharedPreferences, required this.apiClient});

  Future<String> getDeviceToken() async {
    final cached = sharedPreferences.getString(_deviceTokenKey);
    if (cached != null && cached.isNotEmpty) return cached;

    final token = await _registerDevice();
    await sharedPreferences.setString(_deviceTokenKey, token);
    return token;
  }

  Future<String> _registerDevice() async {
    final body = {
      "action": "deviceRegister",
      "deviceRegister": {
        "deviceModel": "RMX3521",
        "deviceFingerprint": "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001/S.f1bb32-7f7fa_1:user/release-keys",
        "deviceBrand": "realme",
        "deviceId": "RE54E2L1",
        "deviceName": "RMX3521_11_C.10",
        "deviceManufacturer": "realme",
        "deviceProduct": "RMX3521",
        "deviceSerialNumber": "unknown"
      }
    };

    try {
      final resp = await apiClient.post(
        '',
        data: jsonEncode(body),
        headers: {
          'authtoken': kAuthToken,
          'Content-Type': 'application/json',
        },
      );

      final Map<String, dynamic> decoded = resp.data is Map
          ? Map<String, dynamic>.from(resp.data)
          : jsonDecode(resp.data.toString()) as Map<String, dynamic>;

      final data = decoded['data'] as Map<String, dynamic>?;
      final token = data?['visitorToken']?.toString();

      if (token == null || token.isEmpty) {
        throw ServerException('Could not register device. Please try again later.');
      }
      return token;
    } on DioError catch (e) {
      throw ServerException(friendlyNetworkMessage(e));
    } catch (_) {
      throw ServerException('Something went wrong while registering your device.');
    }
  }
}


