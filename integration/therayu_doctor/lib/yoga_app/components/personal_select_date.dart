import 'package:flutter/material.dart';

class PersonalDateSection extends StatefulWidget {
  const PersonalDateSection({super.key});

  @override
  State<PersonalDateSection> createState() => _PersonalDateSectionState();
}

class _PersonalDateSectionState extends State<PersonalDateSection> {
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  List<Map<String, TimeOfDay?>> slots = [
    {"from": null, "to": null},
  ];

  void _addSlot() {
    setState(() {
      slots.add({"from": null, "to": null});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Select Date",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            fontFamily: "Poppins",
            color: Color(0xfb646464),
          ),
        ),
        const SizedBox(height: 5),

        // Date Picker
        FractionallySizedBox(
          widthFactor: 0.7,
          child: TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: selectedDate == null
                  ? "Select Date"
                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              suffixIcon: const Icon(Icons.calendar_today_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              isDense: true,
            ),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null) setState(() => selectedDate = picked);
            },
          ),
        ),
        const SizedBox(height: 12),

        const Text(
          "Available Slots",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            fontFamily: "Poppins",
            color: Color(0xfb646464),
          ),
        ),
        const SizedBox(height: 5),

        // Slots List
        Column(
          children: List.generate(slots.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            slots[index]["from"] = picked;
                          });
                        }
                      },
                      child: Container(
                        height: 39,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "From",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            Text(
                              slots[index]["from"] == null
                                  ? "08:00 AM"
                                  : slots[index]["from"]!.format(context),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            slots[index]["to"] = picked;
                          });
                        }
                      },
                      child: Container(
                        height: 39,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "To",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            Text(
                              slots[index]["to"] == null
                                  ? "09:00 AM"
                                  : slots[index]["to"]!.format(context),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
    
        // Add New Slot
        Container(
          height: 41,
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: TextButton.icon(
            onPressed: _addSlot,
            icon: const Icon(Icons.add, color: Colors.teal),
            label: const Text(
              "Add New Slot",
              style: TextStyle(color: Colors.teal),
            ),
          ),
        ),
      ],
    );
  }
}
