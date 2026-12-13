import 'package:flutter/material.dart';

class textfieldinput extends StatelessWidget {
  final bool ispass;
  final TextEditingController textEditingController;
  final String hint;
  final TextInputType textInputType;

  const textfieldinput({
    super.key,
    required this.textEditingController,
    this.ispass=false,
    required this.hint,
    required this.textInputType,
    });

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
          borderSide: Divider.createBorderSide(context)
        );
    return TextField(
      controller: textEditingController,
      obscureText: ispass,
      keyboardType: textInputType,
      decoration: InputDecoration(
        hintText: hint,
        border: inputBorder,
        focusedBorder: inputBorder,
        enabledBorder: inputBorder,
        filled: true,
        contentPadding: const EdgeInsets.all(8)
      ),
    );
  }
}