import 'package:flutter/material.dart';

const int secondaryColor = 0xFFFF6347;
const int primaryColor = 0xFF333333;

class SingleSelectFormField extends FormField<String> {
  SingleSelectFormField({
    super.key,
    required String label,
    required List<String> options,
    required ValueChanged<String?> onSelectionChanged,
    super.onSaved,
    super.initialValue,
    String hint = 'Select an option',
    bool isRequired = false,
    Color labelColor = const Color(0xFF6F7482),
    FontWeight labelFontWeight = FontWeight.w400,
    Border border = const Border(),
  }) : super(
         validator: (String? value) {
           if (!isRequired) return null;
           if (value == null || value.isEmpty) {
             return 'Required';
           }
           return null;
         },
         builder: (FormFieldState<String> state) {
           return _SingleSelectDropdown(
             label: label,
             options: options,
             hint: hint,
             selectedValue: state.value,
             onSelectionChanged: (newSelection) {
               state.didChange(newSelection);
               onSelectionChanged(newSelection);
             },
             isRequired: isRequired,
             showRequired: state.hasError,
             errorMessage: state.errorText,
             labelColor: labelColor,
             labelFontWeight: labelFontWeight,
             border: border,
           );
         },
       );
}

class _SingleSelectDropdown extends StatefulWidget {
  const _SingleSelectDropdown({
    required this.label,
    required this.options,
    required this.hint,
    required this.selectedValue,
    required this.onSelectionChanged,
    required this.isRequired,
    required this.showRequired,
    required this.labelColor,
    required this.labelFontWeight,
    required this.border,
    this.errorMessage,
  });

  final String label;
  final List<String> options;
  final String hint;
  final String? selectedValue;
  final ValueChanged<String?> onSelectionChanged;
  final bool isRequired;
  final bool showRequired;
  final String? errorMessage;
  final Color labelColor;
  final FontWeight labelFontWeight;
  final Border border;

  @override
  State<_SingleSelectDropdown> createState() => _SingleSelectDropdownState();
}

class _SingleSelectDropdownState extends State<_SingleSelectDropdown> {
  bool _isExpanded = false;

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _handleOptionTap(String option) {
    widget.onSelectionChanged(option);
    _toggleExpanded(); // Close dropdown after selection
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontWeight: widget.labelFontWeight,
            fontSize: 16,
            color: widget.labelColor,
          ),
        ),
        const SizedBox(height: 8),

        GestureDetector(
          onTap: _toggleExpanded,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
              border: widget.border,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selectedValue ?? widget.hint,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      letterSpacing: -0.32,
                      color: widget.selectedValue == null
                          ? const Color(0xFF939393)
                          : const Color(0xFF333333),
                    ),
                  ),
                ),
                Icon(
                  _isExpanded
                      ? Icons.arrow_drop_up_sharp
                      : Icons.arrow_drop_down_sharp,
                  color: const Color(0xFF666666),
                ),
              ],
            ),
          ),
        ),

        if (widget.showRequired && widget.errorMessage != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              widget.errorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
              ),
            ),
          ),
        ],

        if (_isExpanded) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEBEBEB)),
            ),
            child: Column(
              children: widget.options.map((option) {
                bool isSelected = widget.selectedValue == option;
                return GestureDetector(
                  onTap: () => _handleOptionTap(option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color:
                              widget.options.indexOf(option) ==
                                  widget.options.length - 1
                              ? Colors.transparent
                              : const Color(0xFFEBEBEB),
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? const Color(secondaryColor)
                                : Colors.white,
                            border: Border.all(
                              color: isSelected
                                  ? const Color(secondaryColor)
                                  : const Color(0xFF939393),
                              width: 1,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 14,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: Color(primaryColor),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}
