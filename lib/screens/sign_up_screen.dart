
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:instagram/resources/auth_methods.dart';
import 'package:instagram/utils/colors.dart';
import 'package:instagram/utils/utils.dart';
import 'package:instagram/widgets/text_field.dart';
import 'package:instagram/screens/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _emailcontroller =
      TextEditingController();

  final TextEditingController _passwordcontroller =
      TextEditingController();

  final TextEditingController _fullnamecontroller =
      TextEditingController();

  final TextEditingController _usernamecontroller =
      TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    _fullnamecontroller.dispose();
    _usernamecontroller.dispose();
    super.dispose();
  }

  // Firebase Authentication ke through account create karne ka function.
  Future<void> signupUser() async {
    if (_emailcontroller.text.trim().isEmpty ||
        _passwordcontroller.text.isEmpty ||
        _usernamecontroller.text.trim().isEmpty ||
        _fullnamecontroller.text.trim().isEmpty) {
      showSnackBar("Please enter all fields", context);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String res = await AuthMethods().SignupUser(
      email: _emailcontroller.text.trim(),
      password: _passwordcontroller.text,
      username: _usernamecontroller.text.trim(),
      fullname: _fullnamecontroller.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (res == "success") {
      showSnackBar("Account created successfully", context);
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
          // Small screens par signup form scroll ho sakega.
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

                  const SizedBox(height: 25),

                  // Default profile avatar.
                  const CircleAvatar(
                    radius: 55,
                    backgroundColor: Color(0xFF262626),
                    child: Icon(
                      Icons.person,
                      size: 55,
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Email input field.
                  textfieldinput(
                    hint: "Enter your email",
                    textEditingController: _emailcontroller,
                    textInputType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 16),

                  // Password input field.
                  textfieldinput(
                    textEditingController: _passwordcontroller,
                    hint: "Enter your password",
                    textInputType: TextInputType.text,
                    ispass: true,
                  ),

                  const SizedBox(height: 16),

                  // Username input field.
                  textfieldinput(
                    hint: "Enter your username",
                    textEditingController: _usernamecontroller,
                    textInputType: TextInputType.text,
                  ),

                  const SizedBox(height: 16),

                  // Full name input field.
                  textfieldinput(
                    hint: "Enter your full name",
                    textEditingController: _fullnamecontroller,
                    textInputType: TextInputType.text,
                  ),

                  const SizedBox(height: 24),

                  // Signup button with loading indicator.
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: Material(
                      color: blueColor,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: _isLoading ? null : signupUser,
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
                                  "Sign Up",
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

                  // Login screen par jane ka option.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Flexible(
                        child: Text(
                          "Already have an account?",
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
                                  const LoginScreen(),
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            "Log in",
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
