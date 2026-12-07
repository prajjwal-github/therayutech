import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:therayu_doctor/doctor_app/components/lable_text_form_field_component.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/profile_sections/profile_section_shell.dart';

/// CR1 — Bank / payout details.
///
/// Payouts route on these values, so a typo silently sends money to the wrong
/// account. Saving therefore requires re-entering the account number, and it
/// must match exactly before the save is dispatched.
class BankSection extends StatefulWidget {
  const BankSection({super.key});

  @override
  State<BankSection> createState() => _BankSectionState();
}

class _BankSectionState extends State<BankSection> {
  final _holder = TextEditingController();
  final _account = TextEditingController();
  final _ifsc = TextEditingController();
  final _pan = TextEditingController();

  String _originalAccount = '';

  @override
  void dispose() {
    for (final c in [_holder, _account, _ifsc, _pan]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Ask the doctor to retype the account number. Only an exact match proceeds.
  Future<bool> _confirmAccountNumber() async {
    final entered = _account.text.trim();
    // Nothing sensitive changed — no need to re-confirm.
    if (entered == _originalAccount) return true;

    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Account Number',
            style: TextStyle(
                fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payouts are sent to this account. Re-enter the account number to confirm.',
              style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: 'Re-enter account number',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: const Color(0xFF35A5B1)),
            onPressed: () =>
                Navigator.pop(ctx, controller.text.trim() == entered),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (ok != true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Account numbers did not match. Nothing was saved.')),
      );
    }
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSectionShell(
      title: 'Bank Details',
      confirmBeforeSave: _confirmAccountNumber,
      onPrefill: (p) {
        _holder.text = p.accountHolder ?? '';
        _account.text = p.accountNumber ?? '';
        _ifsc.text = p.ifsc ?? '';
        _pan.text = p.panCardNumber ?? '';
        _originalAccount = p.accountNumber ?? '';
      },
      buildPayload: () => UpdateDoctorProfileData(
        accountHolder: _holder.text.trim(),
        accountNumber: _account.text.trim(),
        ifsc: _ifsc.text.trim().toUpperCase(),
        panCardNumber: _pan.text.trim().toUpperCase(),
      ),
      fields: (context) => [
        lableTextFormFieldComponent(
          label: 'Account Holder Name',
          controller: _holder,
          hint: 'As printed on the passbook',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'Account Number',
          controller: _account,
          hint: 'e.g. 123456789012',
          keyboardType: TextInputType.number,
          validator: (v) {
            final s = (v ?? '').trim();
            if (s.isEmpty) return 'Required';
            if (!RegExp(r'^\d{9,18}$').hasMatch(s)) {
              return 'Enter a valid account number (9-18 digits)';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'IFSC Code',
          controller: _ifsc,
          hint: 'e.g. HDFC0001234',
          maxLength: 11,
          validator: (v) {
            final s = (v ?? '').trim().toUpperCase();
            if (s.isEmpty) return 'Required';
            if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(s)) {
              return 'Invalid IFSC format';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        lableTextFormFieldComponent(
          label: 'PAN Card Number',
          controller: _pan,
          hint: 'e.g. ABCDE1234F',
          isRequired: false,
          maxLength: 10,
          validator: (v) {
            final s = (v ?? '').trim().toUpperCase();
            if (s.isEmpty) return null; // optional
            final ok = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(s);
            return ok ? null : 'Invalid PAN format';
          },
        ),
        const SizedBox(height: 8),
        const Text(
          'Changing the account number requires confirmation before saving.',
          style: TextStyle(
              fontFamily: 'Poppins', fontSize: 12, color: Color(0xFF939393)),
        ),
      ],
    );
  }
}
