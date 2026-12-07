import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/utils/colors.dart';

class MobileInputField extends StatefulWidget {
  TextEditingController phoneController;
  MobileInputField({super.key, required this.phoneController});

  @override
  State<MobileInputField> createState() => _MobileInputFieldState();
}

class _MobileInputFieldState extends State<MobileInputField> {
  String _selectedCountryCode = '+91';
  List<String> phoneOptions = ['+91'];
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(inactiveColor)),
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
                        style: const TextStyle(color: Color(primaryColor)),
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
                  return t.phoneRequired;
                }
                if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value)) {
                  return t.phoneInvalid;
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
                color: Color(primaryColor),
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                hintText: t.mobileHint,
                hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  letterSpacing: -0.32,
                  fontWeight: FontWeight.w400,
                  color: Color(inactiveColor),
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
