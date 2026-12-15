import 'package:flutter/material.dart';
import 'otp_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneController =
      TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Login or create an Account',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 50),

                  const Center(
                    child: Text(
                      'Welcome\nTOTAL-X',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF006B91),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Center(
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 150,
                      color: Color(0xFF006B91),
                    ),
                  ),

                  const SizedBox(height: 50),

                  const Text('Enter your mobile number'),

                  const SizedBox(height: 10),

                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      prefixText: '+91  ',
                      hintText: 'Mobile number',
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        if (!RegExp(r'^[0-9]{10}$')
                            .hasMatch(phoneController.text.trim())) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Enter a valid mobile number',
                              ),
                            ),
                          );
                        } else {
                           Navigator.push(
                             context,
                            MaterialPageRoute(
                             builder: (context) => OtpPage(
                               phoneNumber: phoneController.text.trim(),
                            ),
                           ),
                          );
                        }
                      },
                      child: const Text('Get OTP'),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    "By continuing, I agree to Total-X's "
                    "Terms and Conditions & Privacy Policy.",
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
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