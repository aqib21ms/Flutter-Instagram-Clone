
import 'package:flutter/material.dart';

class textfieldinput extends StatefulWidget {
  final bool ispass;
  final TextEditingController textEditingController;
  final String hint;
  final TextInputType textInputType;

  const textfieldinput({
    super.key,
    required this.textEditingController,
    this.ispass = false,
    required this.hint,
    required this.textInputType,
  });

  @override
  State<textfieldinput> createState() => _textfieldinputState();
}

class _textfieldinputState extends State<textfieldinput> {
  // Password ki visibility control karna.
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.textEditingController,

      // Password field mein visibility toggle ke mutabiq text show karna.
      obscureText: widget.ispass && !_isPasswordVisible,

      keyboardType: widget.textInputType,

      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),

      cursorColor: const Color(0xFF0095F6),

      decoration: InputDecoration(
        hintText: widget.hint,

        hintStyle: const TextStyle(
          color: Colors.white54,
          fontSize: 14,
        ),

        // Dark background aur rounded input field.
        filled: true,
        fillColor: const Color(0xFF121212),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),

        // Normal input border.
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF262626),
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF262626),
          ),
        ),

        // Input select hone par blue border.
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF0095F6),
            width: 1.5,
          ),
        ),

        // Password ke liye show/hide icon.
        suffixIcon: widget.ispass
            ? IconButton(
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
                icon: Icon(
                  _isPasswordVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white54,
                  size: 20,
                ),
              )
            : null,
      ),
    );
  }
}
