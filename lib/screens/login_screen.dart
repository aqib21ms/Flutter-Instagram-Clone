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
  final TextEditingController _emailcontroller=TextEditingController();
  final TextEditingController _passwordcontroller=TextEditingController();
  bool _isLoading = false;


  @override
  void dispose(){
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    super.dispose();
  }

  Future<void> LoginUser() async{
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
      body: SafeArea(
        child:Container(
          padding: EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ignore: deprecated_member_use
              SvgPicture.asset('assets/ic_instagram.svg',color: primaryColor,),

              const SizedBox(height: 20),

              textfieldinput(
                hint: "enter your username or email",
                textEditingController: _emailcontroller,
                textInputType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20,),
              textfieldinput(
                textEditingController: _passwordcontroller,
                hint: "enter your password",
                textInputType: TextInputType.text,
                ispass: true,
              ),

              SizedBox(height: 20,),

              InkWell(
                onTap:_isLoading ? null : LoginUser,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(4),
                      ),
                      
                    ),
                    
                    color: blueColor,
                    ),

                       child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text("Log In"),
                ),
              ),

              const SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't You have an Account?"),
                  const SizedBox(width: 8,),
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

                    child: Container(
                      child: Text(
                        "sign up",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        )
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  )
                ],
              )
            ],
          ),
        ) 
      ),
    );
  }
}