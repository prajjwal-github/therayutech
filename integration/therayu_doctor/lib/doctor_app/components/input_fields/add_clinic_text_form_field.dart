import 'package:flutter/material.dart';

class AddClinicTextFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final bool isRequired;
  final String hint;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int? maxLength;

  const AddClinicTextFormField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.validator,
    this.isRequired = true,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: const Color(0xFFACACAC)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: const Color(0xFFACACAC)),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: const Color(0xFFACACAC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: const Color(0xFFACACAC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: const Color(0xFFACACAC)),
        ),
      ),
      maxLength: maxLength,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      // if required then only validate also if validator is provider use that else use default
      validator: isRequired
          ? validator ?? (v) => (v == null || v.isEmpty) ? "Required" : null
          : null,
    );
  }
}
