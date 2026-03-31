import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://192.168.1.13:5001'; // Change to your backend IP
  static const String apiKey = 'gps_tracker_key_2024_secure'; // Match your backend API_KEY

  // Register a device/user
  static Future<bool> registerUser({
    required String name,
    required String deviceId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/users/register'),
        headers: {
          'Content-Type': 'application/json',
          'X-API-KEY': apiKey,
        },
        body: jsonEncode({
          'name': name,
          'device_id': deviceId,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Error registering user: $e');
      return false;
    }
  }

  // Get live location for a device
  static Future<Map<String, dynamic>?> getLiveLocation(String deviceId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/tracking/live/$deviceId'),
        headers: {
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error fetching live location: $e');
      return null;
    }
  }

  // Get location history for a device
  static Future<List<Map<String, dynamic>>?> getHistory({
    required String deviceId,
    int limit = 50,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/tracking/history/$deviceId?limit=$limit'),
        headers: {
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      }
      return null;
    } catch (e) {
      print('Error fetching history: $e');
      return null;
    }
  }

  // Get all registered users
  static Future<List<Map<String, dynamic>>?> getAllUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/users/all'),
        headers: {
          'X-API-KEY': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      }
      return null;
    } catch (e) {
      print('Error fetching users: $e');
      return null;
    }
  }
}
