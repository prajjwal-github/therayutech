import 'package:flutter/material.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:therayu_doctor/services/lab_report_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// A patient's lab reports, from the doctor's side: view what the patient
/// uploaded and share one back with a description.
class DoctorLabReportsScreen extends StatefulWidget {
  final int patientId;
  final String patientName;

  const DoctorLabReportsScreen({
    super.key,
    required this.patientId,
    this.patientName = 'Patient',
  });

  @override
  State<DoctorLabReportsScreen> createState() => _DoctorLabReportsScreenState();
}

class _DoctorLabReportsScreenState extends State<DoctorLabReportsScreen> {
  final _service = LabReportService();
  late Future<List<Map<String, dynamic>>> _future;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final all = await _service.getPatientReports(widget.patientId);
    return all
        .where((r) =>
            (r['documentCategory'] ?? '').toString().toUpperCase() == 'LAB')
        .toList();
  }

  void _refresh() => setState(() => _future = _load());

  Future<String?> _askDescription() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('What is this report for?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText: 'e.g. Blood test — CBC, Thyroid panel',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndShare() async {
    final picked = await pickSingleFile();
    if (picked == null) return;
    if (!mounted) return;
    final description = await _askDescription();
    if (description == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      await _service.uploadReport(
        userId: widget.patientId,
        file: picked,
        reportName: description.isEmpty ? null : description,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lab report shared with patient')),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not share: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _open(Map<String, dynamic> report) async {
    final url = (report['documentUrl'] ?? '').toString();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No file attached to this report')),
      );
      return;
    }
    try {
      if (!await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication)) {
        throw Exception('Could not open');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not open report: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.patientName} — Lab Reports')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF3FA5B1),
        onPressed: _uploading ? null : _pickAndShare,
        icon: _uploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.upload_file, color: Colors.white),
        label: const Text('Share', style: TextStyle(color: Colors.white)),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: const [
                SizedBox(height: 120),
                Center(child: Text('Could not load lab reports.')),
              ]);
            }
            final reports = snap.data ?? [];
            if (reports.isEmpty) {
              return ListView(children: const [
                SizedBox(height: 120),
                Icon(Icons.biotech, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Center(child: Text('No lab reports yet')),
                SizedBox(height: 4),
                Center(
                  child: Text('Tap Share to send one to the patient',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              ]);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final r = reports[i];
                final name = (r['reportName'] ?? 'Lab report').toString();
                final verified = r['verifiedByDoctor'] == true;
                return ListTile(
                  leading: const Icon(Icons.biotech, color: Color(0xFFAB47BC)),
                  title:
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(verified
                      ? 'Shared by you'
                      : 'Uploaded by patient'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _open(r),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
