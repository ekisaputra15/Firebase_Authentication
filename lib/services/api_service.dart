import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api';
  static const String _tokenKey = 'auth_token';
  
  final http.Client _httpClient;
  
  ApiService({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  /// Get stored authentication token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Save authentication token
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Clear authentication token
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Build headers with authentication if token exists
  Future<Map<String, String>> _getHeaders({bool requireAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requireAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      } else {
        throw Exception('Authentication token not found');
      }
    }

    return headers;
  }

  /// Perform a GET request
  Future<dynamic> get(String endpoint, {bool requireAuth = false}) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _httpClient.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Perform a POST request
  Future<dynamic> post(String endpoint, {required Map<String, dynamic> body, bool requireAuth = false}) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _httpClient.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Perform a PUT request
  Future<dynamic> put(String endpoint, {required Map<String, dynamic> body, bool requireAuth = false}) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _httpClient.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Perform a DELETE request
  Future<dynamic> delete(String endpoint, {bool requireAuth = false}) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _httpClient.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle HTTP response
  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body.isEmpty ? '{}' : response.body;
    final decodedResponse = jsonDecode(body);

    switch (statusCode) {
      case 200:
      case 201:
        return decodedResponse;
      case 400:
        throw ApiException('Bad Request: ${decodedResponse['message'] ?? 'Invalid request'}');
      case 401:
        throw ApiException('Unauthorized: ${decodedResponse['message'] ?? 'Authentication failed'}');
      case 403:
        throw ApiException('Forbidden: ${decodedResponse['message'] ?? 'Access denied'}');
      case 404:
        throw ApiException('Not Found: ${decodedResponse['message'] ?? 'Resource not found'}');
      case 422:
        throw ValidationException(decodedResponse['errors'] ?? decodedResponse['message'] ?? 'Validation failed');
      case 500:
        throw ApiException('Server Error: ${decodedResponse['message'] ?? 'Internal server error'}');
      default:
        throw ApiException('Unexpected error: Status code $statusCode');
    }
  }

  /// Handle errors
  Exception _handleError(dynamic error) {
    if (error is Exception) return error;
    return ApiException(error.toString());
  }
}

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Custom exception for validation errors
class ValidationException implements Exception {
  final dynamic errors;
  ValidationException(this.errors);

  @override
  String toString() => 'Validation Error: $errors';
}
