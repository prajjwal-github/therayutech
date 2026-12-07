import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Clinical treatment consent (medico-legal): the patient reads the terms,
/// types their name as a signature and agrees. Stored server-side and visible
/// to the doctor. Distinct from the DPDPA privacy gate (ConsentScreen).
class TreatmentConsentScreen extends StatefulWidget {
  const TreatmentConsentScreen({super.key});

  @override
  State<TreatmentConsentScreen> createState() => _TreatmentConsentScreenState();
}

class _TreatmentConsentScreenState extends State<TreatmentConsentScreen> {
  final _api = ApiService();
  final _nameController = TextEditingController();
  bool _agreed = false;
  bool _saving = false;
  late Future<List<Map<String, dynamic>>> _existing;

  @override
  void initState() {
    super.initState();
    _existing = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final userId = await _api.currentUserId();
    if (userId == null) return [];
    return _api.getConsents(userId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_agreed || _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tick the box and type your name.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final userId = await _api.currentUserId();
      if (userId == null) throw Exception('Not logged in');
      await _api.addConsent(userId,
          agreed: true, signatureName: _nameController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Color(secondaryColor),
            content: Text('Consent recorded. Thank you.')),
      );
      setState(() {
        _agreed = false;
        _nameController.clear();
        _existing = _load();
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't save consent. Try again.")),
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
        title: const Text('Treatment Consent',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _existing,
            builder: (context, snap) {
              final list = snap.data ?? [];
              if (list.isEmpty) return const SizedBox.shrink();
              final latest = list.first;
              final at = (latest['signedAt'] ?? '').toString();
              String when = at;
              try {
                when = DateFormat('d MMM yyyy').format(DateTime.parse(at));
              } catch (_) {}
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F6E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_outlined,
                        color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Consent on file — signed $when',
                          style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontSize: 12.5,
                              color: Color(0xFF2E7D32))),
                    ),
                  ],
                ),
              );
            },
          ),
          const Text('Consent to Physiotherapy Treatment',
              style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(primaryColor))),
          const SizedBox(height: 12),
          const Text(
            'I confirm that:\n\n'
            '• I have discussed my condition and treatment plan with my '
            'physiotherapist and had the chance to ask questions.\n\n'
            '• I understand the treatment may involve exercises, manual '
            'therapy and other techniques, and that results can vary.\n\n'
            '• I have shared relevant medical history, medications and '
            'allergies.\n\n'
            '• I can withdraw my consent or stop treatment at any time.\n\n'
            '• I consent to my clinical information being used to plan and '
            'deliver my care.',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 13.5,
                height: 1.5,
                color: Color(0xFF3A3A3A)),
          ),
          const SizedBox(height: 20),
          CheckboxListTile(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v ?? false),
            activeColor: const Color(secondaryColor),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'I have read and agree to the above.',
              style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(primaryColor)),
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Type your full name (signature)',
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
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Text('Give consent',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
