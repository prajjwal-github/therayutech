import 'package:flutter/services.dart';

/// Shared input rules for ROM / goniometry "degrees" fields (CR7).
///
/// A joint angle is a whole number of degrees in the range 0-180, so these
/// fields must reject free text, decimals and out-of-range values at the
/// keyboard rather than letting bad data reach the assessment payload.

const int kDegreeMin = 0;
const int kDegreeMax = 180;

/// Blocks any keystroke/paste that would take the field outside 0-180.
/// Empty is allowed so the field can be cleared (degrees are optional).
class _DegreeRangeFormatter extends TextInputFormatter {
  const _DegreeRangeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final n = int.tryParse(newValue.text);
    if (n == null || n < kDegreeMin || n > kDegreeMax) return oldValue;
    return newValue;
  }
}

/// Digits only, then clamp to 0-180. Use on every degrees TextFormField.
final List<TextInputFormatter> kDegreeInputFormatters = [
  FilteringTextInputFormatter.digitsOnly,
  const _DegreeRangeFormatter(),
];

/// Validator for a degrees field. Blank is accepted (optional field); anything
/// present must be a whole number within 0-180.
String? degreeValidator(String? value) {
  final v = (value ?? '').trim();
  if (v.isEmpty) return null;
  final n = int.tryParse(v);
  if (n == null) return 'Enter a whole number';
  if (n < kDegreeMin || n > kDegreeMax) return 'Must be $kDegreeMin-$kDegreeMax';
  return null;
}
