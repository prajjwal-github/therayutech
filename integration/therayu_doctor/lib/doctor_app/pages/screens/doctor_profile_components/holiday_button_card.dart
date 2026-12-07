import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:therayu_doctor/utils/constants.dart';

class HolidayButtonCard extends StatefulWidget {
  const HolidayButtonCard({super.key});

  @override
  State<HolidayButtonCard> createState() => _HolidayButtonCardState();
}

class _HolidayButtonCardState extends State<HolidayButtonCard> {
  final _storage = const FlutterSecureStorage();
  final _fmt = DateFormat('dd MMM yyyy');

  DateTime? _startDate;
  DateTime? _endDate;
  bool _holidayEnabled = false;
  bool _saving = false;

  // #12 Block-time: block only part of a single day (e.g. a lunch break).
  bool _timeBlock = false;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? const TimeOfDay(hour: 13, minute: 0))
          : (_endTime ?? const TimeOfDay(hour: 14, minute: 0)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  String _fmtTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  Future<int> _getDoctorId() async {
    final s = await _storage.read(key: 'doctorId') ?? '0';
    return int.tryParse(s) ?? 0;
  }

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? (_startDate ?? now).add(const Duration(days: 1)));
    final first = isStart ? now : (_startDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        // Reset end date if it's before new start
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (_timeBlock) {
      if (_startDate == null || _startTime == null || _endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select a date and start/end time')),
        );
        return;
      }
    } else if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both start and end dates')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final drId = await _getDoctorId();
      final url = '$doctorServerIP/api/doctor/$drId/holiday';
      final String startIso;
      final String endIso;
      if (_timeBlock) {
        final d = _startDate!.toIso8601String().split('T').first;
        String hhmm(TimeOfDay t) =>
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
        startIso = '${d}T${hhmm(_startTime!)}';
        endIso = '${d}T${hhmm(_endTime!)}';
      } else {
        startIso =
            '${_startDate!.toIso8601String().split('T').first}T00:00:00';
        endIso = '${_endDate!.toIso8601String().split('T').first}T23:59:59';
      }
      final body = jsonEncode({
        'startDateTime': startIso,
        'endDateTime': endIso,
        'mode': 'BOTH',
      });
      final response = await http
          .post(Uri.parse(url), headers: await _headers(), body: body)
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Holiday saved successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't save holiday. Please try again.")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Something went wrong. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Holiday / Break',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: -0.32,
              height: 1.5,
              color: Color(0xFF0A3547),
            ),
          ),
          const SizedBox(height: 16),

          // Mode toggle: full day(s) vs a time block within one day.
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Full day(s)')),
              ButtonSegment(value: true, label: Text('Time block')),
            ],
            selected: {_timeBlock},
            onSelectionChanged: (s) => setState(() => _timeBlock = s.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: WidgetStateProperty.all(
                  const TextStyle(fontSize: 12.5, fontFamily: 'Poppins')),
            ),
          ),
          const SizedBox(height: 20),

          // Start / single Date
          Text(
            _timeBlock ? 'Date' : 'Start Date',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              letterSpacing: -0.32,
              height: 1.5,
              color: Color(0xFF0A3547),
            ),
          ),
          const SizedBox(height: 8),
          _DatePickerField(
            label: _startDate != null ? _fmt.format(_startDate!) : 'Select Date',
            icon: Icons.calendar_today_outlined,
            onTap: () => _pickDate(isStart: true),
          ),

          const SizedBox(height: 20),

          if (_timeBlock) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('From',
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Color(0xFF0A3547))),
                      const SizedBox(height: 8),
                      _DatePickerField(
                        label: _startTime != null
                            ? _fmtTime(_startTime!)
                            : 'Start time',
                        icon: Icons.access_time,
                        onTap: () => _pickTime(isStart: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('To',
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Color(0xFF0A3547))),
                      const SizedBox(height: 8),
                      _DatePickerField(
                        label: _endTime != null
                            ? _fmtTime(_endTime!)
                            : 'End time',
                        icon: Icons.access_time,
                        onTap: () => _pickTime(isStart: false),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            // End Date
            const Text(
              'End Date',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                letterSpacing: -0.32,
                height: 1.5,
                color: Color(0xFF0A3547),
              ),
            ),
            const SizedBox(height: 8),
            _DatePickerField(
              label:
                  _endDate != null ? _fmt.format(_endDate!) : 'Select Date',
              icon: Icons.calendar_today_outlined,
              onTap: () => _pickDate(isStart: false),
            ),
          ],

          const SizedBox(height: 28),

          // Holiday preview
          if (_startDate != null && _endDate != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF3FA5B1).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Holiday Preview',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0A3547))),
                  const SizedBox(height: 4),
                  Text(
                    '${_fmt.format(_startDate!)} → ${_fmt.format(_endDate!)}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF3FA5B1)),
                  ),
                  Text(
                    '${_endDate!.difference(_startDate!).inDays + 1} day(s)',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF808080)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Enable toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Enable Holiday Mode',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              Switch(
                value: _holidayEnabled,
                onChanged: (v) => setState(() => _holidayEnabled = v),
                activeTrackColor: const Color(0xFF3FA5B1),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3FA5B1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE0E0E0)),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF3FA5B1)),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: label.startsWith('Select') ? const Color(0xFFAAAAAA) : const Color(0xFF0A3547),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectBoxTextWidget extends StatelessWidget {
  const SelectBoxTextWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 41,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
        ),
        const SizedBox(width: 10),
        Text(text),
      ],
    );
  }
}
