import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:therayu_user/blocs/patient_profile/patient_profile_bloc.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_event.dart';
import 'package:therayu_user/blocs/patient_profile/patient_profile_state.dart';
import 'package:therayu_user/components/assesssment_navigations.dart';
import 'package:therayu_user/components/form_components.dart';
import 'package:therayu_user/components/step_indicator.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/city_model.dart';
import 'package:therayu_user/models/create_user_profile.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/utils/colors.dart';

class PatientProfileStep2Contact extends StatefulWidget {
  const PatientProfileStep2Contact({super.key});

  @override
  State<PatientProfileStep2Contact> createState() =>
      _PatientProfileStep2ContactState();
}

class _PatientProfileStep2ContactState
    extends State<PatientProfileStep2Contact> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _pincodeController;
  late TextEditingController _citySearchController;

  int? _cityId;
  String? _cityDisplayName;
  List<CityModel> _citySuggestions = [];
  bool _loadingCities = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<PatientProfileBloc>().state;

    if (state is PatientProfileLoaded) {
      final data = state.data;
      _addressLine1Controller = TextEditingController(text: data.addressLine1 ?? '');
      _addressLine2Controller = TextEditingController(text: data.addressLine2 ?? '');
      _pincodeController = TextEditingController(text: data.pincode ?? '');
      _cityId = data.cityId;
    } else {
      _addressLine1Controller = TextEditingController();
      _addressLine2Controller = TextEditingController();
      _pincodeController = TextEditingController();
    }
    _citySearchController = TextEditingController(text: _cityDisplayName ?? '');
    // Pincode → City (CR #3): when a 6-digit pincode is entered, resolve the
    // area via India Post and auto-select the matching city.
    _pincodeController.addListener(() {
      final pin = _pincodeController.text.trim();
      if (pin.length == 6 && pin != _lastPincode) {
        _lastPincode = pin;
        _lookupPincode(pin);
      }
    });
  }

  String _lastPincode = '';

  Future<void> _lookupPincode(String pin) async {
    try {
      final res = await http
          .get(Uri.parse('https://api.postalpincode.in/pincode/$pin'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body);
      if (data is! List ||
          data.isEmpty ||
          data[0]['Status'] != 'Success' ||
          (data[0]['PostOffice'] as List?)?.isEmpty != false) {
        return;
      }
      final po = data[0]['PostOffice'][0];
      final cityName = (po['District'] ?? po['Block'] ?? '').toString();
      if (cityName.isEmpty) return;
      final results = await _apiService.getCities(cityName);
      if (results.isNotEmpty && mounted) _selectCity(results.first);
    } catch (_) {
      // best-effort — leave city for manual selection
    }
  }

  @override
  void dispose() {
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _pincodeController.dispose();
    _citySearchController.dispose();
    super.dispose();
  }

  Future<void> _searchCities(String query) async {
    if (query.length < 2) {
      setState(() => _citySuggestions = []);
      return;
    }
    setState(() => _loadingCities = true);
    try {
      final results = await _apiService.getCities(query);
      if (mounted) setState(() => _citySuggestions = results);
    } catch (_) {
      if (mounted) setState(() => _citySuggestions = []);
    } finally {
      if (mounted) setState(() => _loadingCities = false);
    }
  }

  void _selectCity(CityModel city) {
    setState(() {
      _cityId = city.id;
      _cityDisplayName = city.displayName;
      _citySearchController.text = city.displayName;
      _citySuggestions = [];
    });
    // City → Pincode (CR #3, reverse direction). A city has many pincodes, so
    // we fill a representative one (matching the district when possible) that
    // the patient can adjust. Only when the pincode is empty, so we never
    // clobber a pincode the user typed (that path already resolved the city).
    _lookupCityPincode(city);
  }

  Future<void> _lookupCityPincode(CityModel city) async {
    if (_pincodeController.text.trim().isNotEmpty) return;
    try {
      final res = await http
          .get(Uri.parse(
              'https://api.postalpincode.in/postoffice/${Uri.encodeComponent(city.name)}'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return;
      final data = jsonDecode(res.body);
      if (data is! List ||
          data.isEmpty ||
          data[0]['Status'] != 'Success' ||
          (data[0]['PostOffice'] as List?)?.isEmpty != false) {
        return;
      }
      final offices = (data[0]['PostOffice'] as List);
      // Prefer a post office in the selected city's district; else the first.
      Map<String, dynamic> match = offices.first as Map<String, dynamic>;
      if (city.district != null) {
        for (final o in offices) {
          if ((o['District'] ?? '').toString().toLowerCase() ==
              city.district!.toLowerCase()) {
            match = o as Map<String, dynamic>;
            break;
          }
        }
      }
      final pin = (match['Pincode'] ?? '').toString();
      if (pin.isNotEmpty && mounted) {
        // Set _lastPincode first so the pincode listener doesn't bounce back
        // into a city lookup (prevents an infinite pincode↔city loop).
        _lastPincode = pin;
        _pincodeController.text = pin;
      }
    } catch (_) {
      // best-effort — leave the pincode for manual entry
    }
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final bloc = context.read<PatientProfileBloc>();
      bloc.add(
        UpdateContactInfo(
          UserProfileData(
            addressLine1: _addressLine1Controller.text.trim(),
            addressLine2: _addressLine2Controller.text.trim(),
            cityId: _cityId,
            pincode: _pincodeController.text.trim().isEmpty
                ? null
                : _pincodeController.text.trim(),
          ),
        ),
      );
      bloc.add(GoToStep(2));
    }
  }

  void _onBack() {
    context.read<PatientProfileBloc>().add(GoToStep(0));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(primaryColor)),
          onPressed: _onBack,
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            StepIndicator(
              currentStep: 2,
              totalSteps: 3,
              onStepTapped: (stepIndex) {
                context.read<PatientProfileBloc>().add(GoToStep(stepIndex));
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.contactInfo,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        letterSpacing: -0.32,
                        color: Color(primaryColor),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 9.59,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x170A3547),
                            blurRadius: 18,
                            offset: Offset(3, 4),
                          ),
                          BoxShadow(
                            color: Color(0x170A3547),
                            blurRadius: 18,
                            offset: Offset(-3, 0),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabeledTextField(
                            label: t.epAddressLine1,
                            controller: _addressLine1Controller,
                            hint: t.ppAddressLine1Hint,
                            validator: (v) =>
                                v == null || v.trim().isEmpty ? t.required : null,
                          ),
                          const SizedBox(height: 16),
                          LabeledTextField(
                            label: t.ppAddressLine2,
                            controller: _addressLine2Controller,
                            hint: t.ppAddressLine2Hint,
                          ),
                          const SizedBox(height: 16),
                          LabeledTextField(
                            label: t.epPincode,
                            controller: _pincodeController,
                            hint: '400001',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return t.required;
                              if (v.trim().length != 6) return t.pincodeInvalid;
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _CitySearchField(
                            controller: _citySearchController,
                            suggestions: _citySuggestions,
                            loading: _loadingCities,
                            selectedCityId: _cityId,
                            onChanged: _searchCities,
                            onSelected: _selectCity,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AssessmentNavigation(
              onBackPressed: _onBack,
              onNextPressed: _onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _CitySearchField extends StatelessWidget {
  final TextEditingController controller;
  final List<CityModel> suggestions;
  final bool loading;
  final int? selectedCityId;
  final ValueChanged<String> onChanged;
  final ValueChanged<CityModel> onSelected;

  const _CitySearchField({
    required this.controller,
    required this.suggestions,
    required this.loading,
    required this.selectedCityId,
    required this.onChanged,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.epCity,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: Color(primaryColor),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: t.ppCitySearch,
            suffixIcon: loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : selectedCityId != null
                    ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                    : null,
          ),
        ),
        if (suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0)),
              boxShadow: const [
                BoxShadow(color: Color(0x1A000000), blurRadius: 8),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: suggestions.length,
              itemBuilder: (_, i) {
                final city = suggestions[i];
                return ListTile(
                  dense: true,
                  title: Text(
                    city.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: city.district != null
                      ? Text(
                          '${city.district}${city.state != null ? ', ${city.state}' : ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        )
                      : null,
                  onTap: () => onSelected(city),
                );
              },
            ),
          ),
      ],
    );
  }
}
