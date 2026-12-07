import 'package:flutter/material.dart';

class SeveritySelector extends StatelessWidget {
  final String? selected; 
  final ValueChanged<String?> onChanged;

  static const List<String> severities = [
    'Mild',
    'Moderate',
    'Severe',
  ];

  const SeveritySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Severity',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: severities.map((s) => ChoiceChip(
            label: Text(s),
            selected: selected == s,
            onSelected: (_) => onChanged(selected == s ? null : s),
          )).toList(),
        ),
      ],
    );
  }
}
