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
  final TextEditingController _emailcontroller = TextEditingController();
  final TextEditingController _passwordcontroller = TextEditingController();
  final TextEditingController _fullnamecontroller = TextEditingController();
  final TextEditingController _usernamecontroller = TextEditingController();
  bool _isLoading = false;
  // Uint8List? _image;

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    _fullnamecontroller.dispose();
    _usernamecontroller.dispose();
    super.dispose();
  }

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
  // void selectImage() async
  // {
  //   Uint8List im= await pickImage(ImageSource.gallery);

  //   setState(() {
  //     _image=im;
  //   });
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.all(50),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ignore: deprecated_member_use
                SvgPicture.asset(
                  'assets/ic_instagram.svg',
                  color: primaryColor,
                ),

                const SizedBox(height: 20),

                // Stack(
                //   children: [
                //     _image!=null?
                //     CircleAvatar(
                //       radius: 64,
                //       backgroundImage: MemoryImage(_image!)
                //       )
                //       : const   CircleAvatar(
                //       radius: 64,
                //       backgroundImage: NetworkImage(
                //         "https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Default_pfp.jpg/250px-Default_pfp.jpg?utm_source=en.wikipedia.org&utm_campaign=parser&utm_content=thumbnail"
                //         ),
                //       ),
                //     Positioned(
                //       bottom: -10,
                //       left: 80,
                //       child: IconButton(
                //         onPressed: selectImage,
                //         icon: const Icon(Icons.add_a_photo),
                //       ),
                //     ),
                //   ],
                // ),
                const CircleAvatar(
                  radius: 64,
                  child: Icon(Icons.person, size: 60),
                ),
                const SizedBox(height: 20),

                textfieldinput(
                  hint: "enter your email",
                  textEditingController: _emailcontroller,
                  textInputType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 20),
                textfieldinput(
                  textEditingController: _passwordcontroller,
                  hint: "enter your password",
                  textInputType: TextInputType.text,
                  ispass: true,
                ),

                SizedBox(height: 20),

                textfieldinput(
                  hint: "enter your username",
                  textEditingController: _usernamecontroller,
                  textInputType: TextInputType.text,
                ),

                SizedBox(height: 20),

                textfieldinput(
                  hint: "enter your full name",
                  textEditingController: _fullnamecontroller,
                  textInputType: TextInputType.text,
                ),

                SizedBox(height: 20),

                InkWell(
                  onTap: _isLoading ? null : signupUser,
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                      ),

                      color: blueColor,
                    ),
                     child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text("Sign Up"),
                  ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("You have an Account?"),
                    const SizedBox(width: 8),
                    GestureDetector(
                       onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: Container(
                        child: Text(
                          "login",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
