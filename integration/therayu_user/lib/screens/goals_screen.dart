import 'package:flutter/material.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// Read-only view of the measurable goals the patient's doctor has set.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final api = ApiService();
    final userId = await api.currentUserId();
    if (userId == null) return [];
    return api.getGoals(userId);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(primaryColor)),
        title: const Text('My Goals',
            style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Color(primaryColor))),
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
            final goals = snap.data ?? [];
            if (goals.isEmpty) {
              return ListView(children: const [
                SizedBox(height: 140),
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No goals set yet.\nYour doctor will add measurable '
                      'targets to guide your recovery.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'PoppinsRegular', color: Color(0xFF939393)),
                    ),
                  ),
                ),
              ]);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: goals.length,
              itemBuilder: (context, i) => _GoalCard(goals[i]),
            );
          },
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Map<String, dynamic> g;
  const _GoalCard(this.g);

  @override
  Widget build(BuildContext context) {
    final achieved = (g['status'] ?? '').toString().toUpperCase() == 'ACHIEVED';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
              color: Color(0x120A3547), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(g['title']?.toString() ?? '',
                    style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(primaryColor))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: achieved
                      ? const Color(0xFFE7F6E9)
                      : const Color(0xFFEAF6F7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(achieved ? 'Achieved 🎉' : 'In progress',
                    style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: achieved
                            ? const Color(0xFF2E7D32)
                            : const Color(secondaryColor))),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metric('Start', g['baseline']?.toString() ?? '—'),
              _arrow(),
              _metric('Now', g['current']?.toString() ?? '—', highlight: true),
              _arrow(),
              _metric('Goal', g['target']?.toString() ?? '—'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _arrow() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Icon(Icons.arrow_forward, size: 16, color: Color(0xFF939393)),
      );

  Widget _metric(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: highlight
                      ? const Color(secondaryColor)
                      : const Color(primaryColor))),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 11,
                  color: Color(0xFF939393))),
        ],
      ),
    );
  }
}
