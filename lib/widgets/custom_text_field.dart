import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.hintText,
    required this.controller,
    this.validator,
    this.clearText = false,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.readOnly = false,
  });

  final String hintText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool clearText;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function(String)? onFieldSubmitted;
  final int? maxLines;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: readOnly,
      obscureText: clearText,
      controller: controller,
      focusNode: focusNode,
      textInputAction: textInputAction,
      keyboardType: maxLines != null && maxLines! > 1 ? TextInputType.multiline : TextInputType.text,
      onFieldSubmitted: onFieldSubmitted,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: readOnly ? Color(0xFF757575):Color(0xFF9E9E9E)),
        filled: true,
        fillColor: readOnly ? Color(0xFFEEEEEE) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD1DAD6), width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:  BorderSide(color: readOnly ? Color(0xFFBDBDBD) : Color(0xFFD1DAD6), width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:  BorderSide(color: readOnly ?Color(0xFFBDBDBD) : Color(0xFFD1DAD6), width: 0.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.2),
        ),
      ),
      validator: validator,
    );
  }
}