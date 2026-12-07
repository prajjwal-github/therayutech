import 'package:flutter/material.dart';

class DurationSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  static const List<String> durations = [
    '1 day',
    '2-3 days',
    '1 week',
    '2+ weeks',
    '1+ month',
    'Chronic (>3 months)',
  ];

  const DurationSelector({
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
          'Duration',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: durations.map((d) {
            return ChoiceChip(
              label: Text(d),
              selected: selected == d,
              onSelected: (_) => onChanged(selected == d ? null : d),
            );
          }).toList(),
        ),
      ],
    );
  }
}
