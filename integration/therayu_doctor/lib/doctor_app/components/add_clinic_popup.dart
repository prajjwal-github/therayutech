import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/components/input_fields/add_clinic_text_form_field.dart';
import 'package:therayu_doctor/doctor_app/models/create_affiliation.dart';
import 'package:therayu_doctor/services/doctor_services.dart';
import 'package:therayu_doctor/utils/colors.dart';

/// Add Clinic — simplified to the four fields the client requested (CR #15-18):
/// Clinic Name, Clinic Type, Address, Pincode. City is derived from the pincode
/// (India Post lookup) so the backend address still resolves.
class AddClinicPopup extends StatefulWidget {
  const AddClinicPopup({super.key});

  @override
  State<AddClinicPopup> createState() => _AddClinicPopupState();
}

class _AddClinicPopupState extends State<AddClinicPopup> {
  final _formKey = GlobalKey<FormState>();

  final _clinicNameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController(text: 'Clinic');
  final _addressCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  String _derivedCity = '';
  String _pincodeHelper = '';
  bool _isLoading = false;
  String _lastLookedUp = '';

  @override
  void initState() {
    super.initState();
    _pincodeCtrl.addListener(() {
      final pin = _pincodeCtrl.text.trim();
      if (pin.length == 6 && pin != _lastLookedUp) {
        _lastLookedUp = pin;
        _lookupCity(pin);
      } else if (pin.length != 6 && _pincodeHelper.isNotEmpty) {
        setState(() {
          _derivedCity = '';
          _pincodeHelper = '';
        });
      }
    });
  }

  @override
  void dispose() {
    _clinicNameCtrl.dispose();
    _typeCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  /// Look up the city/district for a 6-digit pincode via the free India Post
  /// API. Best-effort — a failure just leaves the city blank.
  Future<void> _lookupCity(String pincode) async {
    if (pincode.length != 6) {
      setState(() {
        _derivedCity = '';
        _pincodeHelper = '';
      });
      return;
    }
    setState(() => _pincodeHelper = 'Looking up area…');
    try {
      final res = await http
          .get(Uri.parse('https://api.postalpincode.in/pincode/$pincode'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List &&
            data.isNotEmpty &&
            data[0]['Status'] == 'Success' &&
            (data[0]['PostOffice'] as List?)?.isNotEmpty == true) {
          final po = data[0]['PostOffice'][0];
          final city = (po['District'] ?? po['Block'] ?? '').toString();
          final state = (po['State'] ?? '').toString();
          if (mounted) {
            setState(() {
              _derivedCity = city;
              _pincodeHelper = city.isEmpty ? '' : '$city, $state';
            });
          }
          return;
        }
      }
      if (mounted) setState(() => _pincodeHelper = 'Area not found for this pincode');
    } catch (_) {
      if (mounted) setState(() => _pincodeHelper = '');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final affiliation = CreateAffiliation(
      name: _clinicNameCtrl.text.trim(),
      type: _typeCtrl.text.isEmpty ? 'Clinic' : _typeCtrl.text,
      phone: '',
      altPhone: '',
      email: '',
      addressLine1: _addressCtrl.text.trim(),
      addressLine2: '',
      city: _derivedCity,
      pincode: int.tryParse(_pincodeCtrl.text.trim()) ?? 0,
    );

    setState(() => _isLoading = true);
    try {
      final response = await DoctorServices().createAffiliation(affiliation);
      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        Map<String, dynamic> data = {};
        try {
          data = jsonDecode(response.body) as Map<String, dynamic>;
        } catch (_) {}
        Navigator.pop(context, {
          'id': data['id'],
          'name': affiliation.name,
          'city': affiliation.city,
        });
      } else {
        String msg = "Couldn't add clinic. Please try again.";
        try {
          msg = jsonDecode(response.body)['message'] ?? msg;
        } catch (_) {}
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't add clinic. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        title: const Text("Add Clinic"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                AddClinicTextFormField(
                  label: "Clinic Name",
                  controller: _clinicNameCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter clinic name'
                      : null,
                  hint: "Enter clinic name",
                ),
                DropdownMenu(
                  expandedInsets: EdgeInsets.zero,
                  initialSelection: "Clinic",
                  label: const Text("Clinic Type"),
                  inputDecorationTheme: InputDecorationTheme(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: Color(0xFFACACAC)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: Color(0xFFACACAC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(color: Color(0xFFACACAC)),
                    ),
                  ),
                  controller: _typeCtrl,
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: "Clinic", label: "Private Clinic"),
                    DropdownMenuEntry(value: "Hospital", label: "Hospital-attached"),
                    DropdownMenuEntry(value: "Wellness Centre", label: "Wellness Centre"),
                  ],
                ),
                AddClinicTextFormField(
                  label: "Address",
                  controller: _addressCtrl,
                  hint: "Enter full clinic address",
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter address' : null,
                ),
                AddClinicTextFormField(
                  label: "Pin Code",
                  controller: _pincodeCtrl,
                  hint: "e.g. 411001",
                  maxLength: 6,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  validator: (v) => (v == null || v.trim().length != 6)
                      ? 'Enter a 6-digit pincode'
                      : null,
                ),
                if (_pincodeHelper.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      _pincodeHelper,
                      style: const TextStyle(
                          fontSize: 12, color: Color(secondaryColor)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(secondaryColor),
                    side: const BorderSide(color: Color(secondaryColor)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    foregroundColor: const Color(0xFFFFFFFF),
                    backgroundColor: const Color(secondaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text("Add Clinic"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
