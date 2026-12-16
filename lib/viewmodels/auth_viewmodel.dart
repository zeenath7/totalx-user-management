
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _requestId;
  String? _accessToken;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get requestId => _requestId;
  String? get accessToken => _accessToken;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Send OTP
  Future<bool> sendOtp(String phoneNumber) async {
    if (_isLoading) return false;

    _errorMessage = null;
    _requestId = null;
    _accessToken = null;
    _setLoading(true);

    try {
      _authService.initialize();

      final response =
          await _authService.sendOtp(phoneNumber);

      if (response is Map &&
          response['type'] == 'success' &&
          response['message'] is String &&
          response['message'].toString().isNotEmpty) {
        _requestId = response['message'].toString();
        return true;
      }

      _errorMessage = 'Failed to send OTP.';
      return false;
    } catch (e) {
      _errorMessage = 'Unable to send OTP. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String otp) async {
    if (_isLoading) return false;

    if (_requestId == null) {
      _errorMessage = 'Please request an OTP first.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _accessToken = null;
    _setLoading(true);

    try {
      final response = await _authService.verifyOtp(
        _requestId!,
        otp,
      );

      if (response is Map &&
          response['type'] == 'success' &&
          response['message'] is String &&
          response['message'].toString().isNotEmpty) {
        _accessToken = response['message'].toString();
        return true;
      }

      _errorMessage = 'Invalid or expired OTP.';
      return false;
    } catch (e) {
      _errorMessage = 'Unable to verify OTP.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Resend OTP
  Future<bool> resendOtp() async {
    if (_isLoading) return false;

    if (_requestId == null) {
      _errorMessage = 'Please request an OTP first.';
      notifyListeners();
      return false;
    }

    _errorMessage = null;
    _setLoading(true);

    try {
      final response =
          await _authService.resendOtp(_requestId!);

      if (response is Map &&
          response['type'] == 'success') {
        return true;
      }

      _errorMessage = 'Failed to resend OTP.';
      return false;
    } catch (e) {
      _errorMessage = 'Unable to resend OTP.';
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
