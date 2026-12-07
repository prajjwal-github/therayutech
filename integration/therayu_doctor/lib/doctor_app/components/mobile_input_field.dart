import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/colors.dart' as colors_file;

class MobileInputField extends StatefulWidget {
  final TextEditingController phoneController;
  const MobileInputField({super.key, required this.phoneController});

  @override
  State<MobileInputField> createState() => _MobileInputFieldState();
}

class _MobileInputFieldState extends State<MobileInputField> {
  String _selectedCountryCode = '+91';
  List<String> phoneOptions = ['+91'];
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors_file.inputBorderColor),
      ),
      child: Row(
        children: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCountryCode,
              isDense: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_outlined,
                color: Colors.black,
              ),
              items: phoneOptions.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Row(
                    children: [
                      const Text('🇮🇳', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        value,
                        style: const TextStyle(
                          color: Color(colors_file.primaryColor),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCountryCode = newValue!;
                });
              },
            ),
          ),
          const VerticalDivider(width: 16, thickness: 1, indent: 12, endIndent: 12),
          Expanded(
            child: TextFormField(
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a phone number.';
                }
                if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value)) {
                  return 'Please enter a valid phone number.';
                }
                return null;
              },
              controller: widget.phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                letterSpacing: -0.32,
                fontWeight: FontWeight.w400,
                color: Color(colors_file.primaryColor),
              ),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 16),
                hintText: 'Enter mobile number',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  letterSpacing: -0.32,
                  fontWeight: FontWeight.w400,
                  color: colors_file.textMediumGrey,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
