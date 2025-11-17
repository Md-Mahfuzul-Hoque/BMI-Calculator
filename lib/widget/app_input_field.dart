import 'package:flutter/material.dart';

class AppInputField extends StatelessWidget {
  final String lableText;
  final TextEditingController controller;
  final TextInputType textInputType;
  const AppInputField({
    required this.lableText,
    required this.controller,
    required this.textInputType,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
        controller: controller,
        keyboardType: textInputType,
        decoration : InputDecoration(
            hintText: lableText,
            label: Text(lableText),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                  color: Colors.teal.shade300
              ),
            ),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                    color: Colors.teal
                )
            )
        )
    );
  }
}