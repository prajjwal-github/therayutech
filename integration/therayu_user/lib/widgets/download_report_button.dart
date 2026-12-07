import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

/// A full-width "download as PDF" action used on report screens. Shows a
/// spinner while generating and a SnackBar on failure.
class DownloadReportButton extends StatefulWidget {
  final String label;
  final Future<void> Function() onDownload;

  const DownloadReportButton({
    super.key,
    required this.label,
    required this.onDownload,
  });

  @override
  State<DownloadReportButton> createState() => _DownloadReportButtonState();
}

class _DownloadReportButtonState extends State<DownloadReportButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onDownload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not generate PDF. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _run,
        icon: _busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Color(secondaryColor)),
              )
            : const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: Text(_busy ? 'Generating…' : widget.label),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(secondaryColor),
          side: const BorderSide(color: Color(secondaryColor)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(
              fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
    );
  }
}
