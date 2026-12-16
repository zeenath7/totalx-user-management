
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber;

  const OtpPage({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final TextEditingController otpController =
      TextEditingController();

  Timer? _timer;
  int _secondsRemaining = 30;
  bool _otpVerified = false;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  // Resend OTP countdown
  void startTimer() {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = 30;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_secondsRemaining <= 1) {
          timer.cancel();

          setState(() {
            _secondsRemaining = 0;
          });
        } else {
          setState(() {
            _secondsRemaining--;
          });
        }
      },
    );
  }

  // Verify OTP
  Future<void> handleVerifyOtp() async {
    final otp = otpController.text.trim();

    if (!RegExp(r'^[0-9]{6}$').hasMatch(otp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid 6-digit OTP'),
        ),
      );
      return;
    }

    final authViewModel = context.read<AuthViewModel>();

    final success = await authViewModel.verifyOtp(otp);

    if (!mounted) return;

    if (success) {
      _timer?.cancel();
      otpController.clear();

      setState(() {
        _otpVerified = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'OTP verified successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ??
                'OTP verification failed',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Resend OTP
  Future<void> handleResendOtp() async {
    final authViewModel = context.read<AuthViewModel>();

    final success = await authViewModel.resendOtp();

    if (!mounted) return;

    if (success) {
      otpController.clear();
      startTimer();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP resent successfully'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ??
                'Unable to resend OTP',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('OTP Verification'),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  const Icon(
                    Icons.phonelink_lock,
                    size: 120,
                    color: Color(0xFF006B91),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Verify your mobile number',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Mobile number: +91 ${widget.phoneNumber}',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 30),

                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    enabled: !authViewModel.isLoading &&
                        !_otpVerified,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'Enter 6-digit OTP',
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.black54,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: authViewModel.isLoading ||
                              _otpVerified
                          ? null
                          : handleVerifyOtp,
                      child: authViewModel.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _otpVerified
                                  ? 'OTP Verified'
                                  : 'Verify OTP',
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (!_otpVerified)
                    TextButton(
                      onPressed: _secondsRemaining == 0 &&
                              !authViewModel.isLoading
                          ? handleResendOtp
                          : null,
                      child: Text(
                        _secondsRemaining > 0
                            ? 'Resend OTP in ${_secondsRemaining}s'
                            : 'Resend OTP',
                      ),
                    ),

                  if (_otpVerified)
                    const Text(
                      'Mobile number verified successfully',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
