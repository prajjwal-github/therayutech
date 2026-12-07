import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:therayu_doctor/services/user_api_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Patients waiting for a slot with this doctor, so they can be fitted in or
/// contacted when something opens up.
class DoctorWaitlistScreen extends StatefulWidget {
  const DoctorWaitlistScreen({super.key});

  @override
  State<DoctorWaitlistScreen> createState() => _DoctorWaitlistScreenState();
}

class _DoctorWaitlistScreenState extends State<DoctorWaitlistScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final raw =
        await const FlutterSecureStorage().read(key: 'doctorId') ?? '0';
    final drId = int.tryParse(raw) ?? 0;
    if (drId == 0) return [];
    return UserApiService().fetchDoctorWaitlist(drId);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  Future<void> _offer(Map<String, dynamic> w) async {
    final id = (w['id'] as num?)?.toInt();
    final name = (w['patientName'] ?? 'the patient').toString();
    if (id == null) return;
    final ok = await UserApiService().offerWaitlistSlot(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ok ? const Color(secondaryColor) : Colors.red,
        content: Text(ok
            ? 'Notified $name that a slot is available.'
            : "Couldn't send the offer. Try again."),
      ),
    );
    if (ok) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0A3547),
        title: const Text('Waitlist',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        color: const Color(secondaryColor),
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snap.data ?? [];
            if (list.isEmpty) {
              return ListView(children: const [
                SizedBox(height: 160),
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No one is waiting right now.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Poppins', color: Color(0xFF5A5A5A))),
                  ),
                ),
              ]);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final w = list[i];
                final name = (w['patientName'] ?? 'Patient').toString();
                final at = (w['createdAt'] ?? '').toString();
                final since = at.length >= 10 ? at.substring(0, 10) : at;
                final note = (w['note'] ?? '').toString();
                final userId = (w['userId'] as num?)?.toInt();
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4)
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(0xFFEAF6F7),
                        child: Icon(Icons.person, color: Color(secondaryColor)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name.isEmpty ? 'Patient' : name,
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Color(0xFF0A3547))),
                            Text(
                              'Waiting since $since${note.isNotEmpty ? ' • $note' : ''}',
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: Color(0xFF8A8A8A)),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          FilledButton(
                            onPressed: () => _offer(w),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(secondaryColor),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              minimumSize: const Size(0, 0),
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Offer slot',
                                style: TextStyle(
                                    fontFamily: 'Poppins', fontSize: 12)),
                          ),
                          if (userId != null)
                            TextButton(
                              onPressed: () => Navigator.of(context,
                                      rootNavigator: true)
                                  .pushNamed('patient_profile',
                                      arguments: userId),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('View',
                                  style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: Color(secondaryColor))),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
