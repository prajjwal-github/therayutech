import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:therayu_doctor/services/auth_service.dart';
import 'package:therayu_doctor/services/exercise_service.dart';

class CreatePhysioExercise extends StatefulWidget {
  const CreatePhysioExercise({super.key});

  @override
  State<CreatePhysioExercise> createState() => _CreatePhysioExerciseState();
}

class _CreatePhysioExerciseState extends State<CreatePhysioExercise> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _conditionsCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _repsCtrl = TextEditingController();
  bool _isLoading = false;
  // Discipline auto-selected from the doctor's specialty, with manual override
  // (CR #30).
  String _discipline = 'PHYSIO';

  final _service = ExerciseService();

  @override
  void initState() {
    super.initState();
    _autoSelectDiscipline();
  }

  Future<void> _autoSelectDiscipline() async {
    final spec = (await AuthService.getDoctorSpecialisation() ?? '');
    final qual = (await AuthService.getDoctorQualification() ?? '');
    final p = '$spec $qual'.toLowerCase();
    if (p.contains('bams') || p.contains('ayurved')) {
      if (mounted) setState(() => _discipline = 'AYURVEDIC');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _conditionsCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _repsCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await _service.createExercise(
        name: _nameCtrl.text.trim(),
        conditions: _conditionsCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        duration: int.tryParse(_durationCtrl.text.trim()),
        reps: int.tryParse(_repsCtrl.text.trim()),
        discipline: _discipline,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise created successfully')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't create the exercise. Please try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Exercise',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0A3547),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Discipline'),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'PHYSIO', label: Text('Physiotherapy')),
                  ButtonSegment(value: 'AYURVEDIC', label: Text('Ayurvedic')),
                ],
                selected: {_discipline},
                onSelectionChanged: (s) =>
                    setState(() => _discipline = s.first),
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: WidgetStateProperty.resolveWith((states) =>
                      states.contains(WidgetState.selected)
                          ? Colors.white
                          : const Color(0xFF3FA5B1)),
                  backgroundColor: WidgetStateProperty.resolveWith((states) =>
                      states.contains(WidgetState.selected)
                          ? const Color(0xFF3FA5B1)
                          : Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              _label('Exercise Name *'),
              TextFormField(
                controller: _nameCtrl,
                decoration: _inputDecoration('e.g. Straight Leg Raise'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              _label('Conditions / Body Parts'),
              TextFormField(
                controller: _conditionsCtrl,
                decoration: _inputDecoration('e.g. Knee Osteoarthritis, Low Back Pain'),
              ),
              const SizedBox(height: 16),
              _label('Description / Instructions'),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: _inputDecoration('e.g. Lie on back, raise leg to 30 degrees and hold.'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Duration (mins)'),
                        TextFormField(
                          controller: _durationCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: _inputDecoration('e.g. 10'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Reps'),
                        TextFormField(
                          controller: _repsCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: _inputDecoration('e.g. 15'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF35A5B1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Exercise', style: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0A3547))),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF35A5B1))),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}
