import 'package:flutter/material.dart';

SizedBox lableTextFormFieldComponent({
  required String label,
  required TextEditingController controller,
  String? hint,
  String? placeHolder,
  Color backgroundColor = const Color(0x1AA9A9A9),
  bool isRequired = true,
  String? prefixText,
  TextInputType keyboardType = TextInputType.text,
  int? maxLines = 1,
  bool enabled = true,
  int? maxLength,
  String? Function(String?)? validator,
  TextInputAction action = TextInputAction.next
}) {
  return SizedBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // lable
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: Color(0xFF6F7482),
          ),
        ),
        // input field
        SizedBox(
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            maxLength: maxLength,
            decoration: InputDecoration(
              fillColor: backgroundColor,
              filled: true,
              hint: Text(
                hint ?? "",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  height: 1.5,
                  color: Color(0xFFB8BCCA),
                ),
              ),
              border: InputBorder.none,
              prefixText: prefixText,
            ),
            keyboardType: keyboardType,
            textInputAction: action,
            maxLines: maxLines,
            validator:
                validator ??
                (value) {
                  if (!isRequired) return null;

                  if (value?.isEmpty == true) {
                    return 'Required';
                  } else {
                    return null;
                  }
                },
          ),
        ),
      ],
    ),
  );
}
