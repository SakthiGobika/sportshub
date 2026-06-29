import 'dart:convert';
import 'package:http/http.dart' as http;

/// Base API service for handling HTTP requests to the FastAPI backend
class ApiService {
  // Update this URL to match your backend server
  static const String baseUrl = 'http://localhost:8000';
  
  static const int timeoutSeconds = 30;

  /// Generic GET request
  static Future<http.Response> get(String endpoint, {String? token}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = _buildHeaders(token);
    
    try {
      final response = await http
          .get(uri, headers: headers)
          .timeout(Duration(seconds: timeoutSeconds));
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic POST request
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = _buildHeaders(token);
    
    try {
      final response = await http
          .post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: timeoutSeconds));
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic PUT request
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = _buildHeaders(token);
    
    try {
      final response = await http
          .put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(Duration(seconds: timeoutSeconds));
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic DELETE request
  static Future<http.Response> delete(String endpoint, {String? token}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = _buildHeaders(token);
    
    try {
      final response = await http
          .delete(uri, headers: headers)
          .timeout(Duration(seconds: timeoutSeconds));
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Build headers with optional authorization token
  static Map<String, String> _buildHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  /// Handle and convert errors to user-friendly messages
  static Exception _handleError(dynamic error) {
    if (error is http.ClientException) {
      return Exception('Network error: Unable to connect to server');
    } else if (error.toString().contains('TimeoutException')) {
      return Exception('Request timeout: Server took too long to respond');
    } else if (error.toString().contains('SocketException')) {
      return Exception('Connection error: Check your internet connection');
    }
    return Exception('An unexpected error occurred: $error');
  }

  /// Parse response body safely
  static dynamic parseResponseBody(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } catch (e) {
      return response.body;
    }
  }
}
