import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/components/exercise_library/custom_form_field.dart';
import 'package:therayu_doctor/doctor_app/components/exercise_library/media_upload.dart';
import 'package:therayu_doctor/services/exercise_service.dart';

class CreateCustomExercise extends StatefulWidget {
  const CreateCustomExercise({super.key});

  @override
  State<CreateCustomExercise> createState() => _CreateCustomExerciseState();
}

class _CreateCustomExerciseState extends State<CreateCustomExercise> {
  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _contraindicationsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  int _selectedTypeIndex = 0;
  int _selectedLevelIndex = 0;
  String? _selectedFrequency;
  bool _isLoading = false;

  final _options = ["Pranayama", "Asana"];
  final _levels = ["Beginner", "Intermediate", "Advanced"];
  final _bgColors = [
    Colors.lightGreen.shade50,
    Colors.orange.shade50,
    Colors.pink.shade50,
  ];
  final _textColors = [
    const Color(0xfb0AB41E),
    const Color(0xfbF2994A),
    const Color(0xfbEB5757),
  ];
  final _frequencyData = ["Daily", "Weekly", "Monthly", "Yearly"];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _descriptionCtrl.dispose();
    _stepsCtrl.dispose();
    _durationCtrl.dispose();
    _contraindicationsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ExerciseService().createMeditation(
        name: name,
        type: _options[_selectedTypeIndex],
        category: _categoryCtrl.text.trim(),
        level: _levels[_selectedLevelIndex],
        description: _descriptionCtrl.text.trim(),
        steps: _stepsCtrl.text.trim(),
        durationWeeks: int.tryParse(_durationCtrl.text.trim()),
        frequency: _selectedFrequency,
        contraindications: _contraindicationsCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meditation created successfully')),
        );
        // Return true so the library reloads and shows the new item.
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't save the exercise. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "Create Custom Meditation",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(0xfb0A3547),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xfb5A5A5A)),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromRadius(1),
          child: Divider(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomFormField(
              label: "Exercise Name",
              hint: "Enter Exercise name",
              controller: _nameCtrl,
            ),
            const SizedBox(height: 15),
            const Text(
              "Type of Meditation",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: List.generate(_options.length, (index) {
                final isSelected = _selectedTypeIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTypeIndex = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      margin: EdgeInsets.only(right: index == 0 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xfb3FA5B1) : Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          _options[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xfb3FA5B1),
                            fontWeight: FontWeight.w400,
                            fontFamily: "Poppins",
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 15),
            CustomFormField(label: "Category", hint: "Select", controller: _categoryCtrl),
            const SizedBox(height: 15),
            const Text(
              "Level",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            Row(
              children: List.generate(_levels.length, (index) {
                final isSelected = _selectedLevelIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedLevelIndex = index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      margin: EdgeInsets.only(right: index < _levels.length - 1 ? 8 : 0),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xfb3FA5B1) : _bgColors[index],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? const Color(0xfb3FA5B1) : _bgColors[index],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _levels[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: "Poppins",
                            color: isSelected ? Colors.white : _textColors[index],
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 15),
            CustomFormField(
              label: "Description",
              hint: "Enter detailed description",
              maxLines: 2,
              controller: _descriptionCtrl,
            ),
            const SizedBox(height: 15),
            CustomFormField(
              label: "Steps",
              hint: "Enter steps briefly",
              maxLines: 3,
              controller: _stepsCtrl,
            ),
            const SizedBox(height: 15),
            CustomFormField(
              label: "Duration (Weeks)",
              hint: "Enter number of weeks",
              controller: _durationCtrl,
            ),
            const SizedBox(height: 15),
            const Text(
              "Frequency",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            const SizedBox(height: 5),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xfb8D7575)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xfb3FA5B1)),
                ),
              ),
              hint: const Text(
                "Select frequency",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Poppins',
                  color: Color(0xfb939393),
                ),
              ),
              value: _selectedFrequency,
              items: _frequencyData
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedFrequency = value),
            ),
            const SizedBox(height: 15),
            CustomFormField(
              label: "Contraindications",
              hint: "Enter contraindications",
              controller: _contraindicationsCtrl,
            ),
            const SizedBox(height: 15),
            const Text(
              "Media Upload",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                fontFamily: "Poppins",
                color: Color(0xfb646464),
              ),
            ),
            const SizedBox(height: 5),
            const MediaUpload(),
            const SizedBox(height: 15),
            CustomFormField(
              label: "Doctor Notes (optional)",
              hint: "Enter notes briefly",
              maxLines: 2,
              controller: _notesCtrl,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xfb3FA5B1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        "Save Routine & Assign",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontFamily: "Poppins",
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
