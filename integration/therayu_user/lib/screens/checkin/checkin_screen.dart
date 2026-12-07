import 'package:flutter/material.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Weekly symptom check-in: the patient self-reports pain + a short note so
/// the doctor can spot deterioration between visits.
class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  double _pain = 3;
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      final api = ApiService();
      final userId = await api.currentUserId();
      if (userId == null) throw Exception('Not logged in');
      await api.addCheckin(
        userId,
        type: 'SYMPTOM',
        painLevel: _pain.round(),
        note: _noteController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(secondaryColor),
          content: Text('Check-in sent to your doctor. Thank you!'),
        ),
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't send check-in. Try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text(
          'Weekly Check-in',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'How is your pain today?',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Slide from 0 (no pain) to 10 (worst pain).',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 12,
                color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '${_pain.round()}',
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 48,
                color: Color(secondaryColor),
              ),
            ),
          ),
          Slider(
            value: _pain,
            min: 0,
            max: 10,
            divisions: 10,
            activeColor: const Color(secondaryColor),
            label: '${_pain.round()}',
            onChanged: (v) => setState(() => _pain = v),
          ),
          const SizedBox(height: 20),
          const Text(
            'Anything you want your doctor to know?',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'e.g. Stiffness in the morning, better after walking...',
              hintStyle:
                  TextStyle(fontSize: 13, color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Send to my doctor',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet shown right after a patient marks an exercise done —
/// captures how it felt (POST_EXERCISE check-in). Fire-and-forget.
Future<void> showPostExerciseCheckin(
  BuildContext context, {
  required int exerciseId,
  required String exerciseName,
}) async {
  String? feeling;
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How did "$exerciseName" feel?',
              style: const TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final f in const [
                  ('😀', 'Good'),
                  ('😐', 'Okay'),
                  ('😣', 'Painful'),
                ])
                  _FeelingChip(
                    emoji: f.$1,
                    label: f.$2,
                    onTap: () {
                      feeling = f.$2;
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (feeling == null) return;
  try {
    final api = ApiService();
    final userId = await api.currentUserId();
    if (userId == null) return;
    await api.addCheckin(
      userId,
      type: 'POST_EXERCISE',
      feeling: feeling,
      exerciseId: exerciseId,
      painLevel: feeling == 'Painful' ? 7 : (feeling == 'Okay' ? 4 : 1),
    );
  } catch (_) {
    // fire-and-forget; don't block the patient's flow
  }
}

class _FeelingChip extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _FeelingChip(
      {required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7F9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    fontFamily: 'PoppinsRegular',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(primaryColor))),
          ],
        ),
      ),
    );
  }
}
