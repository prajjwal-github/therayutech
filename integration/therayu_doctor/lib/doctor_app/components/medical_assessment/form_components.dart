import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gradient_slider/gradient_slider.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/images.dart';

class StepHeader extends StatelessWidget {
  final String? assetPath;
  final String title;

  const StepHeader({super.key, this.assetPath, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (assetPath != null) SvgPicture.asset(assetPath!),
        if (assetPath != null) const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(primaryColor),
          ),
        ),
      ],
    );
  }
}

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextAlignVertical? textAlignVertical;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final int maxLines;

  /// When false the field is read-only (e.g. auto-filled patient identity).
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
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          enabled: enabled,
          textAlignVertical: textAlignVertical,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: const Color(0xFF939393),
              letterSpacing: -0.32,
            ),
            filled: true,
            fillColor: const Color(0x1AA9A9A9),
            prefixIcon: prefixIcon,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEBEBEB), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEBEBEB), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFEBEBEB), width: 1),
            ),
          ),
        ),
      ],
    );
  }
}

class ChoiceRadio extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ChoiceRadio({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? const Color(secondaryColor)
        : Colors.grey.shade400;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(secondaryColor), Color(0xFF55C3D0)],
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class DateField extends StatelessWidget {
  final String label;
  final String displayedValue;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final Widget? leadingIcon;

  const DateField({
    super.key,
    required this.label,
    required this.displayedValue,
    required this.onTap,
    this.validator,
    this.leadingIcon,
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
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(0xFF0C3B5D),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            child: TextFormField(
              controller: TextEditingController(text: displayedValue),
              validator: validator,
              decoration: InputDecoration(
                hintText: "Select date",
                filled: true,
                fillColor: const Color(0x1AA9A9A9),
                prefixIcon: leadingIcon,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFEBEBEB),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFEBEBEB),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFEBEBEB),
                    width: 1,
                  ),
                ),
              ),
            ),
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
    Widget buildChoice(String label) {
      final selected = value == label;
      return GestureDetector(
        onTap: () => onChanged(label),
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
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            buildChoice('Male'),
            buildChoice('Female'),
            buildChoice('Other'),
          ],
        ),
      ],
    );
  }
}

class CustomDropdown extends StatelessWidget {
  final String label;
  final FontWeight labelFontWeight;
  final String? value;
  final List<String> options;
  final String hint;
  final bool isExpanded;
  final VoidCallback onTap;
  final ValueChanged<String> onSelected;
  final Color labelColor;
  final Border border;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.options,
    required this.hint,
    required this.isExpanded,
    required this.onTap,
    required this.onSelected,
    this.labelFontWeight = FontWeight.w500,
    this.value,
    this.labelColor = const Color(primaryColor),
    this.border = const Border.fromBorderSide(
      BorderSide(color: Color(0xFFEBEBEB)),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: labelFontWeight,
            fontSize: 16,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
              border: border,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      letterSpacing: -0.32,
                      color: value != null
                          ? const Color(0xFF333333)
                          : const Color(0xFF939393),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFF666666),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 250),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x1AA9A9A9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEBEBEB)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: options.map((option) {
                    bool isSelected = value == option;
                    return GestureDetector(
                      onTap: () => onSelected(option),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: const Color(0xFFEBEBEB),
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
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(secondaryColor)
                                      : const Color(0xFF939393),
                                  width: 1,
                                ),
                              ),
                              child: isSelected
                                  ? Center(
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(secondaryColor),
                                              Color(0xff55C3D0),
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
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
            ),
          ),
        ],
      ],
    );
  }
}

class MultiSelectDropdown extends StatelessWidget {
  final String label;
  final FontWeight labelFontWeight;
  final List<String> selectedValues;
  final List<String> options;
  final String hint;
  final bool isExpanded;
  final VoidCallback onTap;
  final ValueChanged<List<String>> onSelectionChanged;
  final Color labelColor;
  final Border border;
  final bool isRequired;

  const MultiSelectDropdown({
    super.key,
    required this.label,
    required this.selectedValues,
    required this.options,
    required this.hint,
    required this.isExpanded,
    required this.onTap,
    required this.onSelectionChanged,
    this.labelColor = const Color(primaryColor),
    this.labelFontWeight = FontWeight.w500,
    this.border = const Border.fromBorderSide(
      BorderSide(color: Color(0xFFEBEBEB)),
    ),
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    bool showRequired = false;
    if (selectedValues.isEmpty && isRequired) showRequired = true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: labelFontWeight,
            fontSize: 16,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
              border: border,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedValues.isEmpty
                        ? hint
                        : "${selectedValues.length} selected",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      letterSpacing: -0.32,
                      color: selectedValues.isEmpty
                          ? const Color(0xFF939393)
                          : const Color(0xFF333333),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xFF666666),
                ),
              ],
            ),
          ),
        ),
        if (showRequired) ...[
          const Text("Required", style: TextStyle(color: Colors.red)),
        ],
        if (isExpanded) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0x1AA9A9A9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEBEBEB)),
            ),
            child: Column(
              children: options.map((option) {
                bool isSelected = selectedValues.contains(option);
                return GestureDetector(
                  onTap: () {
                    List<String> newSelection = List.from(selectedValues);
                    if (isSelected) {
                      newSelection.remove(option);
                    } else {
                      newSelection.add(option);
                    }
                    onSelectionChanged(newSelection);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: const Color(0xFFEBEBEB),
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
                            borderRadius: BorderRadius.circular(4),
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

class RadioButtonGroup extends StatelessWidget {
  final String label;
  final String? selectedValue;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final bool showOtherOption;
  final TextEditingController? otherController;

  const RadioButtonGroup({
    super.key,
    required this.label,
    this.selectedValue,
    required this.options,
    required this.onChanged,
    this.showOtherOption = false,
    this.otherController,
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
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 14),
        Column(
          children: options.map((option) {
            bool isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onChanged(option),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? const Color(secondaryColor)
                              : const Color(0xFF939393),
                          width: 1,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(secondaryColor),
                                      Color(0xff55C3D0),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: option == 'Other' && showOtherOption && isSelected
                          ? Row(
                              children: [
                                const Text(
                                  'Other',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(primaryColor),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextFormField(
                                    controller: otherController,
                                    decoration: InputDecoration(
                                      hintText: 'Specify...',
                                      hintStyle: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF939393),
                                      ),
                                      filled: true,
                                      fillColor: const Color(0x1AA9A9A9),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 8,
                                            horizontal: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFEBEBEB),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFEBEBEB),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Text(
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
      ],
    );
  }
}

class HorizontalRadioButtonGroup extends StatelessWidget {
  final String label;
  final String? selectedValue;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final bool showOtherOption;
  final TextEditingController? otherController;
  final double spacing;
  final double runSpacing;
  final int columns; // e.g., 2 or 3 per row

  const HorizontalRadioButtonGroup({
    super.key,
    required this.label,
    this.selectedValue,
    required this.options,
    required this.onChanged,
    this.showOtherOption = false,
    this.otherController,
    this.spacing = 16,
    this.runSpacing = 12,
    this.columns = 3,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final colCount = columns.clamp(1, options.length);
        final itemWidth = (maxWidth - spacing * (colCount - 1)) / colCount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              children: options.map((option) {
                final isSelected = selectedValue == option;
                return SizedBox(
                  width: itemWidth,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(option),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? const Color(secondaryColor)
                                  : const Color(0xFF939393),
                              width: 1,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(secondaryColor),
                                          Color(0xff55C3D0),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            option,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: Color(primaryColor),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (showOtherOption && selectedValue == 'Other') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: otherController,
                decoration: InputDecoration(
                  hintText: 'Please specify...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF939393),
                  ),
                  filled: true,
                  fillColor: const Color(0x1AA9A9A9),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFEBEBEB)),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class BodyMapSelector extends StatelessWidget {
  final List<String> selectedSites;
  final ValueChanged<List<String>> onSelectionChanged;
  final String label;

  const BodyMapSelector({
    super.key,
    required this.selectedSites,
    required this.onSelectionChanged,
    required this.label,
  });

  // Joint/Site options for body map
  static const List<String> _jointOptions = [
    'Shoulder (R)',
    'Shoulder (L)',
    'Elbow (R)',
    'Elbow (L)',
    'Wrist (R)',
    'Wrist (L)',
    'Hip (R)',
    'Hip (L)',
    'Knee (R)',
    'Knee (L)',
    'Ankle (R)',
    'Ankle (L)',
    'Neck',
    'Spine',
    'Jaw',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 16),

        // Selected sites display as tags
        if (selectedSites.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedSites.map((site) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F4FD),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(secondaryColor)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      site,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        List<String> newSelection = List.from(selectedSites);
                        newSelection.remove(site);
                        onSelectionChanged(newSelection);
                      },
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Color(secondaryColor),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],

        // Joint selection grid
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0x1AA9A9A9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBEBEB)),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _jointOptions.length,
            itemBuilder: (context, index) {
              final joint = _jointOptions[index];
              final isSelected = selectedSites.contains(joint);

              return GestureDetector(
                onTap: () {
                  List<String> newSelection = List.from(selectedSites);
                  if (isSelected) {
                    newSelection.remove(joint);
                  } else {
                    newSelection.add(joint);
                  }
                  onSelectionChanged(newSelection);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE8F4FD) : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? const Color(secondaryColor)
                          : const Color(0xFFEBEBEB),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      joint,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: isSelected
                            ? const Color(secondaryColor)
                            : const Color(primaryColor),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class PainSiteSelector extends StatefulWidget {
  final List<String>? initialSelectedSites;
  final ValueChanged<List<String>>? onSelectionChanged;

  const PainSiteSelector({
    super.key,
    this.initialSelectedSites,
    this.onSelectionChanged,
  });

  @override
  State<PainSiteSelector> createState() => _PainSiteSelectorState();
}

class _PainSiteSelectorState extends State<PainSiteSelector> {
  List<String> selectedSites = [];

  final Map<int, String> bodyParts = {
    1: "Left Shoulder",
    2: "Right Shoulder",
    3: "Left Elbow",
    4: "Right Elbow",
    5: "Left Wrist",
    6: "Right Wrist",
    7: "Left Knee",
    8: "Right Knee",
    9: "Left Ankle",
    10: "Right Ankle",
    11: "Neck",
    12: "Upper Back",
    13: "Lower Back",
    14: "Hip",
  };

  @override
  void initState() {
    super.initState();
    selectedSites = List<String>.from(widget.initialSelectedSites ?? []);
  }

  @override
  void didUpdateWidget(PainSiteSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSelectedSites != oldWidget.initialSelectedSites) {
      selectedSites = List<String>.from(widget.initialSelectedSites ?? []);
    }
  }

  void toggleSelection(int id) {
    setState(() {
      final siteName = bodyParts[id];
      if (siteName != null) {
        if (selectedSites.contains(siteName)) {
          selectedSites.remove(siteName);
        } else {
          selectedSites.add(siteName);
        }
        widget.onSelectionChanged?.call(selectedSites);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Body diagram
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Image.asset(Assessment.bodyImageFront),
                  // Front view hotspots
                  Positioned(
                    top: 55,
                    left: 27,
                    child: HotspotMarker(
                      id: 1,
                      isSelected: selectedSites.contains("Left Shoulder"),
                      selectionOrder: selectedSites.contains("Left Shoulder")
                          ? selectedSites.indexOf("Left Shoulder") + 1
                          : null,
                      onTap: () => toggleSelection(1),
                    ),
                  ),
                  Positioned(
                    top: 52,
                    left: 93,
                    child: HotspotMarker(
                      id: 2,
                      isSelected: selectedSites.contains("Right Shoulder"),
                      selectionOrder: selectedSites.contains("Right Shoulder")
                          ? selectedSites.indexOf("Right Shoulder") + 1
                          : null,
                      onTap: () => toggleSelection(2),
                    ),
                  ),
                  Positioned(
                    top: 106,
                    left: 24,
                    child: HotspotMarker(
                      id: 3,
                      isSelected: selectedSites.contains("Left Elbow"),
                      selectionOrder: selectedSites.contains("Left Elbow")
                          ? selectedSites.indexOf("Left Elbow") + 1
                          : null,
                      onTap: () => toggleSelection(3),
                    ),
                  ),
                  Positioned(
                    top: 106,
                    left: 105,
                    child: HotspotMarker(
                      id: 4,
                      isSelected: selectedSites.contains("Right Elbow"),
                      selectionOrder: selectedSites.contains("Right Elbow")
                          ? selectedSites.indexOf("Right Elbow") + 1
                          : null,
                      onTap: () => toggleSelection(4),
                    ),
                  ),
                  Positioned(
                    top: 146,
                    left: 16,
                    child: HotspotMarker(
                      id: 5,
                      isSelected: selectedSites.contains("Left Wrist"),
                      selectionOrder: selectedSites.contains("Left Wrist")
                          ? selectedSites.indexOf("Left Wrist") + 1
                          : null,
                      onTap: () => toggleSelection(5),
                    ),
                  ),
                  Positioned(
                    top: 147,
                    left: 112,
                    child: HotspotMarker(
                      id: 6,
                      isSelected: selectedSites.contains("Right Wrist"),
                      selectionOrder: selectedSites.contains("Right Wrist")
                          ? selectedSites.indexOf("Right Wrist") + 1
                          : null,
                      onTap: () => toggleSelection(6),
                    ),
                  ),
                  Positioned(
                    top: 230,
                    left: 49,
                    child: HotspotMarker(
                      id: 7,
                      isSelected: selectedSites.contains("Left Knee"),
                      selectionOrder: selectedSites.contains("Left Knee")
                          ? selectedSites.indexOf("Left Knee") + 1
                          : null,
                      onTap: () => toggleSelection(7),
                    ),
                  ),
                  Positioned(
                    top: 230,
                    left: 77,
                    child: HotspotMarker(
                      id: 8,
                      isSelected: selectedSites.contains("Right Knee"),
                      selectionOrder: selectedSites.contains("Right Knee")
                          ? selectedSites.indexOf("Right Knee") + 1
                          : null,
                      onTap: () => toggleSelection(8),
                    ),
                  ),
                  Positioned(
                    top: 285,
                    left: 76,
                    child: HotspotMarker(
                      id: 9,
                      isSelected: selectedSites.contains("Left Ankle"),
                      selectionOrder: selectedSites.contains("Left Ankle")
                          ? selectedSites.indexOf("Left Ankle") + 1
                          : null,
                      onTap: () => toggleSelection(9),
                    ),
                  ),
                  Positioned(
                    top: 285,
                    left: 50,
                    child: HotspotMarker(
                      id: 10,
                      isSelected: selectedSites.contains("Right Ankle"),
                      selectionOrder: selectedSites.contains("Right Ankle")
                          ? selectedSites.indexOf("Right Ankle") + 1
                          : null,
                      onTap: () => toggleSelection(10),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Image.asset(Assessment.bodyImageSide),
                  // Side view hotspots
                  Positioned(
                    top: 86,
                    left: 35,
                    child: HotspotMarker(
                      id: 11,
                      isSelected: selectedSites.contains("Neck"),
                      selectionOrder: selectedSites.contains("Neck")
                          ? selectedSites.indexOf("Neck") + 1
                          : null,
                      onTap: () => toggleSelection(11),
                    ),
                  ),
                  Positioned(
                    top: 159,
                    left: 43,
                    child: HotspotMarker(
                      id: 12,
                      isSelected: selectedSites.contains("Upper Back"),
                      selectionOrder: selectedSites.contains("Upper Back")
                          ? selectedSites.indexOf("Upper Back") + 1
                          : null,
                      onTap: () => toggleSelection(12),
                    ),
                  ),
                  Positioned(
                    top: 190,
                    left: 22,
                    child: HotspotMarker(
                      id: 13,
                      isSelected: selectedSites.contains("Lower Back"),
                      selectionOrder: selectedSites.contains("Lower Back")
                          ? selectedSites.indexOf("Lower Back") + 1
                          : null,
                      onTap: () => toggleSelection(13),
                    ),
                  ),
                  Positioned(
                    top: 255,
                    left: 40,
                    child: HotspotMarker(
                      id: 14,
                      isSelected: selectedSites.contains("Hip"),
                      selectionOrder: selectedSites.contains("Hip")
                          ? selectedSites.indexOf("Hip") + 1
                          : null,
                      onTap: () => toggleSelection(14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Selected sites display
        if (selectedSites.isNotEmpty)
          Wrap(
            spacing: 16,
            children: selectedSites
                .map(
                  (site) => Chip(
                    label: Text(
                      site,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                        letterSpacing: -0.32,
                        color: Color(0xff939393),
                      ),
                    ),
                    backgroundColor: const Color(0xffe2f2f4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(
                        color: Color(0xffEBEBEB),
                        width: 1,
                      ),
                    ),
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () {
                      setState(() {
                        selectedSites.remove(site);
                        widget.onSelectionChanged?.call(selectedSites);
                      });
                    },
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class HotspotMarker extends StatelessWidget {
  final int id;
  final bool isSelected;
  final VoidCallback onTap;
  final int? selectionOrder;

  const HotspotMarker({
    super.key,
    required this.id,
    required this.isSelected,
    required this.onTap,
    required this.selectionOrder,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isSelected ? 21 : 16,
        height: isSelected ? 21 : 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(secondaryColor), Color(0xff55C3D0)],
                )
              : const LinearGradient(
                  colors: [Color(0xcc8B919E), Color(0xcc8B919E)],
                ),
        ),
        child: Center(
          child: Container(
            width: isSelected ? 13 : 8,
            height: isSelected ? 13 : 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? const Color(0xff6FF1E4)
                  : const Color(0xffffffff),
            ),
            child: isSelected
                ? Center(
                    child: Text(
                      selectionOrder.toString(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox(),
          ),
        ),
      ),
    );
  }
}

class PainScaleVAS extends StatefulWidget {
  final String? atRestValue;
  final String? onActivityValue;
  final Function(String) onAtRestChanged;
  final Function(String) onOnActivityChanged;

  const PainScaleVAS({
    super.key,
    this.atRestValue,
    this.onActivityValue,
    required this.onAtRestChanged,
    required this.onOnActivityChanged,
  });

  @override
  State<PainScaleVAS> createState() => _PainScaleVASState();
}

class _PainScaleVASState extends State<PainScaleVAS> {
  late double _atRestSliderValue;
  late double _onActivitySliderValue;

  @override
  void initState() {
    super.initState();
    _atRestSliderValue = widget.atRestValue != null
        ? double.tryParse(widget.atRestValue!) ?? 0.0
        : 0.0;
    _onActivitySliderValue = widget.onActivityValue != null
        ? double.tryParse(widget.onActivityValue!) ?? 0.0
        : 0.0;
  }

  @override
  void didUpdateWidget(PainScaleVAS oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.atRestValue != oldWidget.atRestValue) {
      _atRestSliderValue = widget.atRestValue != null
          ? double.tryParse(widget.atRestValue!) ?? 0.0
          : 0.0;
    }
    if (widget.onActivityValue != oldWidget.onActivityValue) {
      _onActivitySliderValue = widget.onActivityValue != null
          ? double.tryParse(widget.onActivityValue!) ?? 0.0
          : 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // At Rest Slider
        _buildSliderSection(
          label: 'At Rest',
          value: _atRestSliderValue,
          onChanged: (value) {
            setState(() {
              _atRestSliderValue = value;
            });
            widget.onAtRestChanged(value.round().toString());
          },
        ),

        const SizedBox(height: 30),

        // On Activity Slider
        _buildSliderSection(
          label: 'On Activity',
          value: _onActivitySliderValue,
          onChanged: (value) {
            setState(() {
              _onActivitySliderValue = value;
            });
            widget.onOnActivityChanged(value.round().toString());
          },
        ),
      ],
    );
  }

  Widget _buildSliderSection({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            // Slider
            Expanded(
              child: GradientSlider(
                thumbAsset: Assessment.sliderThumb,
                inactiveTrackColor: const Color(0x80A9A9A9),
                thumbHeight: 20,
                thumbWidth: 20,
                trackHeight: 9,
                activeTrackGradient: LinearGradient(
                  colors: [Color(secondaryColor), Color(0xff55C3D0)],
                ),
                slider: Slider(
                  value: value,
                  onChanged: onChanged,
                  min: 0,
                  max: 5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class NumberInputField extends StatelessWidget {
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? hint;
  final int? minValue;
  final int? maxValue;

  const NumberInputField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.minValue,
    this.maxValue,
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
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x1aA9A9A9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Color(primaryColor),
                  ),
                  decoration: InputDecoration(
                    hintText: hint ?? 'Enter value',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: Color(0xFF939393),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                  controller: TextEditingController(
                    text: value?.toString() ?? '',
                  ),
                  onChanged: (val) {
                    if (val.isEmpty) {
                      onChanged(null);
                      return;
                    }
                    final parsedValue = int.tryParse(val);
                    if (parsedValue != null) {
                      if (minValue != null && parsedValue < minValue!) return;
                      if (maxValue != null && parsedValue > maxValue!) return;
                      onChanged(parsedValue);
                    }
                  },
                ),
              ),
              Container(width: 1, height: 30, color: const Color(0xFFEBEBEB)),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      final currentValue = value ?? 0;
                      final newValue = currentValue + 1;
                      if (maxValue == null || newValue <= maxValue!) {
                        onChanged(newValue);
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 23,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFEBEBEB),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        size: 16,
                        color: Color(0xFF939393),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      final currentValue = value ?? 0;
                      final newValue = currentValue - 1;
                      if (minValue == null || newValue >= minValue!) {
                        onChanged(newValue >= 0 ? newValue : 0);
                      }
                    },
                    child: SizedBox(
                      width: 40,
                      height: 23,
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: Color(0xFF939393),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
