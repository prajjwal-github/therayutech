import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class CreditCardOptionTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputAction? inputAction;
  final bool isRequired;

  const CreditCardOptionTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.inputAction = TextInputAction.next,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: "PoppinsRegular",
            color: Color(primaryColor),
            fontWeight: FontWeight.w400,
            fontSize: 16,
            letterSpacing: 0,
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          onChanged: onChanged,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: Color(primaryColor),
            letterSpacing: 0,
          ),
          textInputAction: inputAction,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(0xFF9E9E9E),
            ),
            suffixIcon: suffixIcon,
            suffixIconConstraints: BoxConstraints(maxWidth: 20, maxHeight: 20),
            suffixIconColor: const Color(0xFF9E9E9E),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: 0,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: const BorderSide(
                color: Color(primaryColor),
                width: 1,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: const BorderSide(
                color: Color(primaryColor),
                width: 1,
              ),
            ),
            errorBorder: UnderlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE33629), width: 1),
            ),
            focusedErrorBorder: UnderlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE33629), width: 1),
            ),
          ),
          validator:
              validator ??
              (value) {
                if (!isRequired) return null;
                if (value?.isEmpty == true) {
                  return 'required';
                } else {
                  return null;
                }
              },
        ),
      ],
    );
  }
}
