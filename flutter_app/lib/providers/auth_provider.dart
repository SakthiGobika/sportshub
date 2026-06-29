import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/api_response.dart';
import '../services/auth_service.dart';

/// Authentication provider for managing user authentication state
class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  String? _demoOTP;
  bool _requiresRegistration = false;
  String? _pendingMobileNumber;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get demoOTP => _demoOTP;
  bool get requiresRegistration => _requiresRegistration;
  String? get pendingMobileNumber => _pendingMobileNumber;
  bool get isAuthenticated => _user != null;

  /// Initialize provider and check for existing auth
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isAuth = await AuthService.isAuthenticated();
      if (isAuth) {
        final userJson = await AuthService.getToken();
        if (userJson != null) {
          // For offline support, create a basic user from stored data
          // In production, you'd want to store full user data
          _user = User(
            id: 'cached',
            name: 'Cached User',
            email: 'cached@example.com',
            mobileNumber: '0000000000',
            role: 'user',
          );
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send OTP to mobile number
  Future<bool> sendOTP(String mobileNumber) async {
    _isLoading = true;
    _errorMessage = null;
    _demoOTP = null;
    notifyListeners();

    try {
      final response = await AuthService.sendOTP(mobileNumber);

      if (response.success && response.data != null) {
        _demoOTP = response.data;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Failed to send OTP';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Verify OTP and login/register user
  Future<bool> verifyOTP({
    required String mobileNumber,
    required String otp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _requiresRegistration = false;
    _pendingMobileNumber = null;
    notifyListeners();

    try {
      final request = OTPVerifyRequest(
        mobileNumber: mobileNumber,
        otp: otp,
      );

      final response = await AuthService.verifyOTP(request);

      if (response.success) {
        _demoOTP = null;
        
        // Check if registration is required
        if (response.data != null && response.data!.user != null) {
          // User exists, login successful
          _user = response.data!.user;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          // New user, requires registration
          _requiresRegistration = true;
          _pendingMobileNumber = mobileNumber;
          _isLoading = false;
          notifyListeners();
          return true; // Return true to indicate OTP was valid, but registration needed
        }
      } else {
        _errorMessage = response.error ?? response.message ?? 'OTP verification failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register new user (after OTP verification)
  Future<bool> register({
    required String mobileNumber,
    required String name,
    required String email,
    DateTime? dateOfBirth,
    String role = 'player',
    String gender = 'other',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = RegisterRequest(
        mobileNumber: mobileNumber,
        name: name,
        email: email,
        dateOfBirth: dateOfBirth?.toIso8601String(),
        role: role,
        gender: gender,
      );

      final response = await AuthService.register(request);

      if (response.success && response.data != null) {
        _user = response.data!.user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.error ?? response.message ?? 'Registration failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await AuthService.logout();
      _user = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Update user data
  void updateUser(User user) {
    _user = user;
    notifyListeners();
  }
}
