import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:therayu_doctor/services/file_pick.dart';
import 'package:therayu_doctor/services/lab_report_service.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Lets the doctor attach a clinical photo (posture, X-ray, wound, swelling)
/// to a patient's record. Reuses the patient-report upload, tagged as an
/// assessment image so it lands in the patient's reports.
Future<void> attachAssessmentImage(BuildContext context, int userId) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Attach assessment photo',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined,
                color: Color(secondaryColor)),
            title: const Text('Take photo',
                style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined,
                color: Color(secondaryColor)),
            title: const Text('Choose from gallery',
                style: TextStyle(fontFamily: 'Poppins')),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == null) return;

  final picked =
      await ImagePicker().pickImage(source: source, imageQuality: 80);
  if (picked == null || !context.mounted) return;

  // Optional label.
  final labelController = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Label this photo',
          style: TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16)),
      content: TextField(
        controller: labelController,
        decoration: const InputDecoration(
          hintText: 'e.g. Posture (lateral), Knee swelling',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Upload'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    const SnackBar(content: Text('Uploading photo…')),
  );
  try {
    await LabReportService().uploadReport(
      userId: userId,
      // fromXFile reads the bytes on the web, where XFile.path is a blob: URL
      // that the multipart upload cannot open.
      file: await PickedUpload.fromXFile(picked),
      reportName: labelController.text.trim().isEmpty
          ? 'Assessment photo'
          : labelController.text.trim(),
      category: 'ASSESSMENT',
      type: 'Assessment Image',
    );
    messenger.showSnackBar(
      const SnackBar(
          backgroundColor: Color(secondaryColor),
          content: Text('Photo attached to the patient record')),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't upload the photo. Try again.")),
    );
  }
}
