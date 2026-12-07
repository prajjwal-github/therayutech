import 'package:flutter/material.dart';

class ComplaintsSelector extends StatelessWidget {
  final String? selectedCommon;
  final ValueChanged<String?> onCommonChanged;
  final List<String> selectedOther;
  final ValueChanged<List<String>> onOtherChanged;

  static const List<String> commonComplaints = [
    'Headache',
    'Back Pain',
    'Fever',
    'Cough',
    'Stomach Pain',
  ];

  static const List<String> otherComplaintOptions = [
    'Fatigue',
    'Vomiting',
    'Dizziness',
    'Shortness of Breath',
    'Nausea',
    'Other',
  ];

  const ComplaintsSelector({
    super.key,
    required this.selectedCommon,
    required this.onCommonChanged,
    required this.selectedOther,
    required this.onOtherChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chief Complaint',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: commonComplaints.map((complaint) {
            return ChoiceChip(
              label: Text(complaint),
              selected: selectedCommon == complaint,
              onSelected: (_) => onCommonChanged(
                selectedCommon == complaint ? null : complaint,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        const Text(
          'Other Complaints',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: otherComplaintOptions.map((complaint) {
            final selected = selectedOther.contains(complaint);
            return FilterChip(
              label: Text(complaint),
              selected: selected,
              onSelected: (val) {
                final updated = List<String>.from(selectedOther);
                if (val) {
                  updated.add(complaint);
                } else {
                  updated.remove(complaint);
                }
                onOtherChanged(updated);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
