import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// You'll need to define these color constants somewhere in your project,
// or replace them with explicit Color values (like 0xFFXXXXXX).
// For this example, I'll use placeholders that must be defined.
const int secondaryColor = 0xFFFF6347; // Example: A red-orange color
const int primaryColor = 0xFF333333; // Example: A dark grey color

class MultiSelectFormField extends FormField<List<String>> {
  MultiSelectFormField({
    super.key,
    required String label,
    required List<String> options,
    required ValueChanged<List<String>>
    onSelectionChanged, // Added this to notify parent
    super.onSaved,
    List<String> super.initialValue = const [],
    String hint = 'Select one or more options',
    bool isRequired = false,
    Color labelColor = const Color(0xFF6F7482),
    FontWeight labelFontWeight = FontWeight.w400,
    Border border = const Border(),
  }) : super(
         validator: (List<String>? value) {
           if (!isRequired) return null;
           if (value == null || value.isEmpty) {
             return 'Required';
           }
           return null;
         },
         builder: (FormFieldState<List<String>> state) {
           return _MultiSelectDropdown(
             label: label,
             options: options,
             hint: hint,
             selectedValues: state.value ?? [],
             onSelectionChanged: (newSelection) {
               // Update the FormField's internal value when the selection changes
               state.didChange(newSelection);
               // Also call the external callback to notify the parent widget
               onSelectionChanged(newSelection);
             },
             isRequired: isRequired,
             showRequired:
                 state.hasError, // Show error message if validation fails
             errorMessage: state.errorText, // Pass the error message
             labelColor: labelColor,
             labelFontWeight: labelFontWeight,
             border: border,
           );
         },
       );
}

// Internal StatefulWidget to manage the expansion state and render the UI.
class _MultiSelectDropdown extends StatefulWidget {
  const _MultiSelectDropdown({
    required this.label,
    required this.options,
    required this.hint,
    required this.selectedValues,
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
  final List<String> selectedValues;
  final ValueChanged<List<String>> onSelectionChanged;
  final bool isRequired;
  final bool showRequired;
  final String? errorMessage;
  final Color labelColor;
  final FontWeight labelFontWeight;
  final Border border;

  @override
  State<_MultiSelectDropdown> createState() => _MultiSelectDropdownState();
}

class _MultiSelectDropdownState extends State<_MultiSelectDropdown> {
  // Local state for the dropdown's expanded/collapsed status
  bool _isExpanded = false;

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _handleOptionTap(String option) {
    List<String> newSelection = List.from(widget.selectedValues);
    if (newSelection.contains(option)) {
      newSelection.remove(option);
    } else {
      newSelection.add(option);
    }
    // Notify the parent FormField (which calls the onChanged/onSaved)
    widget.onSelectionChanged(newSelection);
  }

  @override
  void didUpdateWidget(covariant _MultiSelectDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedValues != widget.selectedValues) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // // Determine the border for the main selection box based on validation
    // final Border border = widget.showRequired
    //     ? Border.all(color: Colors.red, width: 1.0)
    //     : Border.all(color: const Color(0xFFEBEBEB), width: 1.0);

    return TapRegion(
      onTapOutside: (_) {
        if (_isExpanded) {
          setState(() => _isExpanded = false);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            widget.label,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: Color(0xFF6F7482),
            ),
          ),
          const SizedBox(height: 8),

          // Main Dropdown/Selection Area
          Container(
            padding: const EdgeInsets.only(left: 16, right: 8, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9), // Your original background color
              borderRadius: BorderRadius.circular(8),
              border: widget.border, // Use the dynamically determined border
            ),
            child: Row(
              children: [
                Expanded(
                  child: widget.selectedValues.isEmpty
                      ? Text(
                          widget.hint,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w300,
                            fontSize: 13,
                            letterSpacing: -0.32,
                            height: 0.15,
                            color: const Color(0xFFB8BCCA)
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: widget.selectedValues.map((value) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3FA5B1).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    value,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(primaryColor),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () {
                                    final updatedSelection = List<String>.from(
                                      widget.selectedValues,
                                    )..remove(value);

                                    widget.onSelectionChanged(updatedSelection);
                                  },
                                  child: SvgPicture.asset(
                                    "assets/icons/cross_icon.svg",
                                    height: 10,
                                    width: 10,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                ),
                IconButton(
                  onPressed: _toggleExpanded,
                  icon: Icon(
                    _isExpanded
                        ? Icons.arrow_drop_up_sharp
                        : Icons.arrow_drop_down_sharp,
                    color: const Color(0xFF667085),
                  ),
                ),
              ],
            ),
          ),

          // Error Message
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

          // Expanded Options List
          if (_isExpanded) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0x1AA9A9A9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEBEBEB)),
              ),
              child: Column(
                children: widget.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  bool isSelected = widget.selectedValues.contains(option);
                  return GestureDetector(
                    onTap: () => _handleOptionTap(option),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        // Add a bottom border to all options except possibly the last one
                        border: Border(
                          bottom: BorderSide(
                            color: index == widget.options.length - 1
                                ? Colors
                                      .transparent // No border for the last item
                                : const Color(0xFFEBEBEB),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Custom Checkbox
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: isSelected
                                  ? const Color(0xFF35A5B1)
                                  : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF35A5B1)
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
                          // Option Text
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
      ),
    );
  }
}
