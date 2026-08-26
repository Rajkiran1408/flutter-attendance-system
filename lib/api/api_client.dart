import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiResponse {
  final bool success;
  final int statusCode;
  final dynamic data;
  final String? message;

  ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    this.message,
  });
}

class ApiClient {
  static String baseUrl =
      'https://smart-attendance-system-edf8.onrender.com/api';

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access');
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('refresh');
  }

  static Future<void> setTokens(String access, String refresh) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access', access);
    await prefs.setString('refresh', refresh);
  }

  static Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access');
    await prefs.remove('refresh');
    await prefs.remove('user_role');
    await prefs.remove('username');
    await prefs.remove('user_name');
  }

  static Future<Map<String, String>> _getHeaders({bool isJson = true}) async {
    final token = await getAccessToken();
    final headers = <String, String>{};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<ApiResponse> get(String endpoint) async {
    return _sendRequest(
      () async {
        final headers = await _getHeaders();
        final response = await http.get(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
        );
        return response;
      },
      endpoint,
      'GET',
    );
  }

  static Future<ApiResponse> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest(
      () async {
        final headers = await _getHeaders();
        final response = await http.post(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
          body: jsonEncode(body),
        );
        return response;
      },
      endpoint,
      'POST',
      body,
    );
  }

  static Future<ApiResponse> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest(
      () async {
        final headers = await _getHeaders();
        final response = await http.put(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
          body: jsonEncode(body),
        );
        return response;
      },
      endpoint,
      'PUT',
      body,
    );
  }

  static Future<ApiResponse> delete(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest(
      () async {
        final headers = await _getHeaders();
        final request = http.Request('DELETE', Uri.parse('$baseUrl$endpoint'));
        request.headers.addAll(headers);
        request.body = jsonEncode(body);
        final streamedResponse = await request.send();
        return await http.Response.fromStream(streamedResponse);
      },
      endpoint,
      'DELETE',
      body,
    );
  }

  static Future<ApiResponse> uploadFile(
    String endpoint,
    String filePath,
  ) async {
    try {
      final token = await getAccessToken();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint'),
      );
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(await http.MultipartFile.fromPath('file', filePath));
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _parseResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: 'Network error or file access issue: $e',
      );
    }
  }

  static Future<ApiResponse> getBytes(String endpoint) async {
    return _sendRequest(
      () async {
        final headers = await _getHeaders(isJson: false);
        final response = await http.get(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
        );
        return response;
      },
      endpoint,
      'GET',
    );
  }

  static Future<List<int>?> downloadBytes(String endpoint) async {
    try {
      final headers = await _getHeaders(isJson: false);
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<ApiResponse> _sendRequest(
    Future<http.Response> Function() requestFn,
    String endpoint,
    String method, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      var response = await requestFn();

      // Handle 401 token refresh
      if (response.statusCode == 401) {
        final refreshed = await _tryTokenRefresh();
        if (refreshed) {
          // Retry original request once
          response = await requestFn();
        } else {
          await clearAuth();
          return ApiResponse(
            success: false,
            statusCode: 401,
            message: 'Session expired. Please log in again.',
          );
        }
      }

      return _parseResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: 'Network connection failed: $e',
      );
    }
  }

  static Future<bool> _tryTokenRefresh() async {
    final refresh = await getRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/token/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refresh}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['access'] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('access', data['access']);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  static ApiResponse _parseResponse(http.Response response) {
    dynamic decodedData;
    String? message;

    try {
      if (response.body.isNotEmpty) {
        decodedData = jsonDecode(response.body);
        if (decodedData is Map<String, dynamic>) {
          message = (decodedData['message'] as String?) ?? (decodedData['detail'] as String?);
        }
      }
    } catch (_) {
      decodedData = response.bodyBytes;
    }

    final isSuccess = response.statusCode >= 200 && response.statusCode < 300;

    return ApiResponse(
      success: isSuccess,
      statusCode: response.statusCode,
      data: decodedData,
      message: message ?? (isSuccess ? 'Success' : 'Request failed'),
    );
  }
}
