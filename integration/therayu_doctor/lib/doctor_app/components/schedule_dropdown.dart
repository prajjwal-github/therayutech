// ALTERNATIVE SOLUTION: Custom dropdown that doesn't have Material issues
import 'package:flutter/material.dart';

Widget scheduleDropDownMenuAlt({
  required Map<String, dynamic> entries,
  dynamic initialValue,
  ValueChanged<dynamic>? onChanged,
  double width = 127,
}) {
  return Container(
    height: 45,
    width: width,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Color(0x4B8D7575)),
      color: Colors.white,
    ),
    child: DropdownButtonFormField<dynamic>(
      value: initialValue,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: InputBorder.none,
      ),
      style: TextStyle(fontSize: 14, height: 1.2, color: Colors.black),
      dropdownColor: Colors.white,
      onChanged: onChanged,
      items: entries.entries.map((entry) {
        return DropdownMenuItem<dynamic>(
          value: entry.value,
          child: Text(entry.key),
        );
      }).toList(),
    ),
  );
}

// BETTER FIX: Use DropdownButton instead of DropdownMenu
Widget scheduleDropDownMenu({
  required Map<String, dynamic> entries,
  dynamic initialValue,
  TextEditingController? dropdownController,
  double width = 127,
  ValueChanged<dynamic>? onChanged,
}) {
  return Container(
    height: 45,
    width: width,
    padding: EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Color(0x4B8D7575)),
      color: Colors.white,
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<dynamic>(
        value: initialValue,
        style: TextStyle(fontSize: 14, height: 1.2, color: Colors.black),
        dropdownColor: Colors.white,
        isExpanded: true,
        icon: Icon(Icons.arrow_drop_down, color: Colors.grey),
        onChanged: (newValue) {
          if (dropdownController != null) {
            dropdownController.text = newValue.toString();
          }
          onChanged?.call(newValue);
        },
        items: entries.entries.map((entry) {
          return DropdownMenuItem<dynamic>(
            value: entry.value,
            child: Text(entry.key),
          );
        }).toList(),
      ),
    ),
  );
}