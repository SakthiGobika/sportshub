import 'user.dart';

/// Generic API response wrapper for handling backend responses
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? error;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  /// Create success response
  factory ApiResponse.success({T? data, String? message}) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
    );
  }

  /// Create error response
  factory ApiResponse.error({String? error, String? message}) {
    return ApiResponse<T>(
      success: false,
      error: error,
      message: message,
    );
  }

  /// Create from JSON
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'] != null ? fromJsonT(json['data']) : null,
      error: json['error'],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
    };
  }
}

/// OTP request model for sending OTP to mobile number
class OTPRequest {
  final String mobileNumber;

  OTPRequest({
    required this.mobileNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile_number': mobileNumber,
    };
  }
}

/// OTP verification model
class OTPVerifyRequest {
  final String mobileNumber;
  final String otp;

  OTPVerifyRequest({
    required this.mobileNumber,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile_number': mobileNumber,
      'otp': otp,
    };
  }
}

/// Register request model
class RegisterRequest {
  final String mobileNumber;
  final String name;
  final String email;
  final String? dateOfBirth;
  final String role;
  final String gender;

  RegisterRequest({
    required this.mobileNumber,
    required this.name,
    required this.email,
    this.dateOfBirth,
    this.role = 'player',
    this.gender = 'other',
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile_number': mobileNumber,
      'name': name,
      'email': email,
      'date_of_birth': dateOfBirth,
      'role': role,
      'gender': gender,
    };
  }
}

/// Auth response model with JWT token
class AuthResponse {
  final String token;
  final User user;

  AuthResponse({
    required this.token,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? json['access_token'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user': user.toJson(),
    };
  }
}
