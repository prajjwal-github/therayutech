import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
// import 'package:therayu_user/utils/colors.dart';

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextAlignVertical? textAlignVertical;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final int maxLines;
  final bool enabled;

  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textAlignVertical,
    this.validator,
    this.prefixIcon,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: Color(0xff6F7482),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          textAlignVertical: textAlignVertical,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w300,
              fontSize: 13,
              color: const Color(0xFFB8BCCA),
              // letterSpacing: 1%,
            ),
            filled: true,
            fillColor: const Color(0xffF8FAFC),
            prefixIcon: prefixIcon,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 12,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
          ),
        ),
      ],
    );
  }
}

class SexSelector extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onChanged;
  final String title;
  final Color labelColor;
  final Color selectedColor;

  const SexSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.title = "Sex",
    this.labelColor = const Color(0xFF0C3B5D),
    this.selectedColor = const Color(0xFF1DB6C7),
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    // The stored value stays English ('Male'/'Female'/'Other'); only the shown
    // text is localized so the backend still receives a stable value.
    Widget buildChoice(String optValue, String label) {
      final selected = value == optValue;
      return GestureDetector(
        onTap: () => onChanged(optValue),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? selectedColor : Colors.grey.shade400,
                  width: 1,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [selectedColor, const Color(0xff55C3D0)],
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: labelColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: Color(0xff6F7482),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            buildChoice('Male', t.genderMale),
            buildChoice('Female', t.genderFemale),
            buildChoice('Other', t.genderOther),
          ],
        ),
      ],
    );
  }
}
