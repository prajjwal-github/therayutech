import 'package:flutter/material.dart';

class GroupDateSection extends StatefulWidget {
  const GroupDateSection({super.key});

  @override
  State<GroupDateSection> createState() => _GroupDateSectionState();
}

class _GroupDateSectionState extends State<GroupDateSection> {
  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  int maxParticipants = 25;
  final TextEditingController participantController = TextEditingController();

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
        const SizedBox(height: 8),

        // Date Picker
        FractionallySizedBox(
          widthFactor: 0.5,
          child: TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: selectedDate == null
                  ? "Select Date"
                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              hintStyle: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
              suffixIcon: const Icon(Icons.calendar_today_rounded),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Color(0xfb8D75754D)),
              ),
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
        // const Spacer(),
        const SizedBox(height: 12),

        Text(
          "Set Time",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            fontFamily: "Poppins",
            color: Color(0xfb646464),
          ),
        ),
        SizedBox(height: 5),
        // Time Pickers Row
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) setState(() => startTime = picked);
                },
                child: Container(
                  height: 39,
                  width: 165,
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
                        startTime == null
                            ? "08:00 AM"
                            : startTime!.format(context),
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
                  if (picked != null) setState(() => endTime = picked);
                },
                child: Container(
                  height: 39,
                  width: 165,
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
                        endTime == null ? "09:00 AM" : endTime!.format(context),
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
        const SizedBox(height: 12),

        // Max Participants
        const Text(
          "Max Participants",
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            fontFamily: "Poppins",
            color: Color(0xfb646464)
          ),
        ),
        const SizedBox(height: 5),
        FractionallySizedBox(
          widthFactor: 0.2,
          child: Container(
            height: 39,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Placeholder text
                Text(
                  "$maxParticipants",
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    color: Colors.grey,
                  ),
                ),
                // Up and Down arrows stacked vertically
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          maxParticipants++;
                        });
                      },
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        size: 18,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (maxParticipants > 1) {
                            maxParticipants--;
                          }
                        });
                      },
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
