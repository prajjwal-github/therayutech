import 'package:flutter/material.dart';

SizedBox labledFileSelectorFormFieldComponent({
  required String label,
  required TextEditingController controller,
  String? hint,
  String? placeHolder,
  Color backgroundColor = const Color(0xFFF8FAFC),
  bool isRequired = true,
  String? prefixText,
  TextInputType keyboardType = TextInputType.text,
  int? maxLines = 1,
  bool enabled = true,
  int? maxLength,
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
        Container(
          padding: EdgeInsets.only(left: 12, right: 12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  enabled: enabled,
                  maxLength: maxLength,
                  decoration: InputDecoration(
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
                  maxLines: maxLines,
                  validator: (value) {
                    if (!isRequired) return null;

                    if (value?.isEmpty == true) {
                      return 'Required';
                    } else {
                      return null;
                    }
                  },
                ),
              ),

              // Icon
              Icon(Icons.file_upload_outlined),
            ],
          ),
        ),
      ],
    ),
  );
}
