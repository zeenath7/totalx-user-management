import 'package:sendotp_flutter_sdk/sendotp_flutter_sdk.dart';

class AuthService {
  static const String widgetId =
      String.fromEnvironment('MSG91_WIDGET_ID');

  static const String authToken =
      String.fromEnvironment('MSG91_WIDGET_TOKEN');

  void initialize() {
    if (widgetId.isEmpty || authToken.isEmpty) {
      throw StateError('MSG91 configuration is missing');
    }

    OTPWidget.initializeWidget(widgetId, authToken);
  }

  Future<dynamic> sendOtp(String phoneNumber) async {
    return await OTPWidget.sendOTP({
      'identifier': '91$phoneNumber',
    });
  }

  Future<dynamic> verifyOtp(
    String requestId,
    String otp,
  ) async {
    return await OTPWidget.verifyOTP({
      'reqId': requestId,
      'otp': otp,
    });
  }

  Future<dynamic> resendOtp(String requestId) async {
    return await OTPWidget.retryOTP({
      'reqId': requestId,
    });
  }
}