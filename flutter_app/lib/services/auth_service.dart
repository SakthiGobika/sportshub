import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_response.dart';
import '../models/user.dart';
import 'api_service.dart';

/// Authentication service handling OTP-based login, registration, and JWT token management
class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  /// Send OTP to mobile number
  static Future<ApiResponse<String>> sendOTP(String mobileNumber) async {
    try {
      final request = OTPRequest(mobileNumber: mobileNumber);
      final response = await ApiService.post(
        '/api/auth/send-otp',
        body: request.toJson(),
      );

      final data = ApiService.parseResponseBody(response);
      print('Send OTP Response: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Parsed data: $data');
      
      if (response.statusCode == 200) {
        // For demo purposes, return the OTP from response
        final otp = data['otp'] ?? data['demo_otp'] ?? '123456';
        print('Extracted OTP: $otp');
        return ApiResponse.success(
          data: otp,
          message: 'OTP sent successfully',
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Failed to send OTP',
          message: data['message'] ?? 'Unable to send OTP',
        );
      }
    } catch (e) {
      print('Send OTP Error: $e');
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Verify OTP and login/register user
  static Future<ApiResponse<AuthResponse?>> verifyOTP(
    OTPVerifyRequest request,
  ) async {
    try {
      final response = await ApiService.post(
        '/api/auth/verify-otp',
        body: request.toJson(),
      );

      final data = ApiService.parseResponseBody(response);
      print('Verify OTP Response: ${response.statusCode}');
      print('Response body: ${response.body}');
      print('Parsed data: $data');
      
      if (response.statusCode == 200) {
        // Check if registration is required
        if (data['requires_registration'] == true) {
          print('Registration required for user');
          return ApiResponse.success(
            data: null, // No user data, registration required
            message: data['message'] ?? 'Please complete registration',
          );
        }
        
        // User exists, login successful
        print('User exists, creating AuthResponse');
        final authResponse = AuthResponse.fromJson(data);
        print('AuthResponse created: ${authResponse.user.name}');
        await _saveAuthData(authResponse);
        print('Auth data saved');
        return ApiResponse.success(
          data: authResponse,
          message: 'Login successful',
        );
      } else {
        print('OTP verification failed with status: ${response.statusCode}');
        return ApiResponse.error(
          error: data['error'] ?? 'OTP verification failed',
          message: data['message'] ?? 'Invalid OTP',
        );
      }
    } catch (e) {
      print('Verify OTP Error: $e');
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Register a new user (after OTP verification)
  static Future<ApiResponse<AuthResponse>> register(
    RegisterRequest request,
  ) async {
    try {
      final response = await ApiService.post(
        '/api/auth/register',
        body: request.toJson(),
      );

      final data = ApiService.parseResponseBody(response);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(data);
        await _saveAuthData(authResponse);
        return ApiResponse.success(
          data: authResponse,
          message: 'Registration successful',
        );
      } else {
        return ApiResponse.error(
          error: data['error'] ?? 'Registration failed',
          message: data['message'] ?? 'Unable to register user',
        );
      }
    } catch (e) {
      return ApiResponse.error(error: e.toString());
    }
  }

  /// Logout user and clear stored data
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  /// Get stored JWT token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get stored user data
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      try {
        return User.fromJson({'user': userJson});
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Save authentication data locally
  static Future<void> _saveAuthData(AuthResponse authResponse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, authResponse.token);
    
    // Store user data as JSON string for offline support
    final userMap = authResponse.user.toJson();
    final userJson = userMap.toString();
    await prefs.setString(_userKey, userJson);
  }

  /// Update stored user data
  static Future<void> updateUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, user.toJson().toString());
  }
}
