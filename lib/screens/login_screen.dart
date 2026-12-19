
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/widgets/text_field.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/utils/utils.dart';
import 'package:instagram/screens/sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailcontroller =
      TextEditingController();

  final TextEditingController _passwordcontroller =
      TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    super.dispose();
  }

  // Firebase Authentication ke through login karne ka function.
  Future<void> LoginUser() async {
    if (_emailcontroller.text.trim().isEmpty ||
        _passwordcontroller.text.isEmpty) {
      showSnackBar("Please enter all fields", context);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String res = await AuthMethods().LoginUser(
      email: _emailcontroller.text.trim(),
      password: _passwordcontroller.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (res == "success") {
      showSnackBar("Account Login successfully", context);
    } else {
      showSnackBar(res, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          // Small screens par content scroll ho sakega.
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 400,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Instagram logo.
                  SvgPicture.asset(
                    'assets/ic_instagram.svg',
                    width: 180,
                    colorFilter: ColorFilter.mode(
                      primaryColor,
                      BlendMode.srcIn,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Email input field.
                  textfieldinput(
                    hint: "Enter your username or email",
                    textEditingController: _emailcontroller,
                    textInputType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 18),

                  // Password input field.
                  textfieldinput(
                    textEditingController: _passwordcontroller,
                    hint: "Enter your password",
                    textInputType: TextInputType.text,
                    ispass: true,
                  ),

                  const SizedBox(height: 24),

                  // Login button with loading indicator.
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: Material(
                      color: blueColor,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: _isLoading ? null : LoginUser,
                        borderRadius: BorderRadius.circular(8),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                                  height: 23,
                                  width: 23,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  "Log In",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Sign Up screen par jane ka option.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: Text(
                          "Don't have an account?",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const SignUpScreen(),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            "Sign up",
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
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
