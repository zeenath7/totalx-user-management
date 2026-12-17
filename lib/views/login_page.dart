import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> handleGoogleSignIn(
    BuildContext context,
  ) async {
    final authViewModel = context.read<AuthViewModel>();

    final success =
        await authViewModel.signInWithGoogle();

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authViewModel.errorMessage ??
                'Google Sign-In failed',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel =
        context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 360,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,

                children: [
                  const Text(
                    'Login or create an Account',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 80),

                  const Text(
                    'Welcome\nTOTAL-X',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006B91),
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Temporary illustration
                  const SizedBox(
                    height: 234,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 180,
                      color: Color(0xFF006B91),
                    ),
                  ),

                  const SizedBox(height: 55),

                  // Google Sign-In button
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        side: const BorderSide(
                          color: Color(0xFFDADCE0),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(6),
                        ),
                      ),

                      onPressed: authViewModel.isLoading
                          ? null
                          : () =>
                              handleGoogleSignIn(context),

                      child: authViewModel.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Text(
                                  'G',
                                  style: TextStyle(
                                    color: Color(0xFF4285F4),
                                    fontSize: 23,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Continue With Google',
                                  style: TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text.rich(
                    TextSpan(
                      text:
                          "By Continuing, I agree to TotalX's ",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                      children: [
                        TextSpan(
                          text: 'Terms and condition',
                          style: TextStyle(
                            color: Color(0xFF4285F4),
                          ),
                        ),
                        TextSpan(text: ' & '),
                        TextSpan(
                          text: 'privacy policy',
                          style: TextStyle(
                            color: Color(0xFF4285F4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}