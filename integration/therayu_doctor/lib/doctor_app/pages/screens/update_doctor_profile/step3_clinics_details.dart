import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_events.dart';
import 'package:therayu_doctor/doctor_app/blocs/clinic/clinic_states.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_bloc.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_event.dart';
import 'package:therayu_doctor/doctor_app/blocs/update_doctor_profile/update_doctor_profile_state.dart';
import 'package:therayu_doctor/doctor_app/components/add_clinic_popup.dart';
import 'package:therayu_doctor/doctor_app/components/custom_button.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/form_components.dart';
import 'package:therayu_doctor/doctor_app/components/medical_assessment/step_indicator.dart';
import 'package:therayu_doctor/doctor_app/models/update_doctor_profile.dart';
import 'package:therayu_doctor/utils/colors.dart';
import 'package:therayu_doctor/utils/debouncer.dart';

class Step3ClinicsDetails extends StatefulWidget {
  const Step3ClinicsDetails({super.key});

  @override
  State<Step3ClinicsDetails> createState() => _Step3ClinicsDetailsState();
}

class _Step3ClinicsDetailsState extends State<Step3ClinicsDetails> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _clinicController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Affiliation> _selectedClinics = [];
  final Debouncer _debouncer = Debouncer(
    milliseconds: 1000,
  ); // Initialize debouncer
  List _searchResults = []; // To store API search results
  bool _isLoading = false;
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<UpdateDoctorProfileBloc>().state;
    if (state is UpdateDoctorProfileLoaded) {
      final data = state.data;
      _selectedClinics = data.affiliations ?? [];
    }
    _clinicController.addListener(_onSearchChanged);
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        // Delay so a tap on a suggestion can fire its onTap before the
        // dropdown is removed from the tree.
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && !_focusNode.hasFocus) {
            setState(() {
              _showDropdown = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _clinicController.removeListener(_onSearchChanged);
    _clinicController.dispose();
    _focusNode.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debouncer.run(() {
      final query = _clinicController.text;
      if (query.isNotEmpty) {
        setState(() {
          _showDropdown = true;
        });
        _searchClinics(query);
      } else {
        // Clear search results if the text field is empty
        setState(() {
          _searchResults = [];
          _showDropdown = false;
        });
      }
    });
  }

  // A placeholder method for fetching clinic data from an API
  Future<void> _searchClinics(String query) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    context.read<ClinicBloc>().add(SearchClinic(query: query));
  }

  // CR #21 — only Pages 1 & 2 are mandatory to explore the app. Clinic (Page 3),
  // registration (4) and bank (5) are needed before the doctor goes live and
  // accepts appointments, but they no longer block finishing onboarding. The
  // patient-facing visibility filter already hides doctors without a clinic, so
  // skipping here simply keeps the profile off the patient list until added.
  void _onNext() {
    final bloc = context.read<UpdateDoctorProfileBloc>();
    bloc.add(
      UpdateClinicsDetails(
        UpdateDoctorProfileData(affiliations: _selectedClinics),
      ),
    );
    bloc.add(const GoToStep(3));
  }

  void _onFinishNow() {
    final bloc = context.read<UpdateDoctorProfileBloc>();
    bloc.add(
      UpdateClinicsDetails(
        UpdateDoctorProfileData(affiliations: _selectedClinics),
      ),
    );
    bloc.add(const SendDataToServer());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClinicBloc, ClinicStates>(
      listener: (context, state) {
        if (state is ClinicLoading) {
          setState(() {
            _isLoading = true;
          });
        } else if (state is ClinicLoaded) {
          setState(() {
            _searchResults = state.clinics;
            _isLoading = false;
          });
        } else if (state is ClinicError) {
          setState(() {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Couldn't search clinics. Please try again.")));
            _searchResults = [];
            _isLoading = false;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(backgroundColor: Colors.white),
        backgroundColor: Colors.white,
        body: Form(
          key: _formKey,
          child: SafeArea(
            child: Column(
              children: [
                // progress steps
                StepIndicator(
                  currentStep: 3,
                  totalSteps: 5,
                  onStepTapped: (stepIndex) {
                    context.read<UpdateDoctorProfileBloc>().add(
                      GoToStep(stepIndex),
                    );
                  },
                ),
                // body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      spacing: 14,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //title
                        StepHeader(title: "Clinics"),
                        const SizedBox(height: 32),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // lable
                            Text(
                              "Clinic",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                height: 1.5,
                                color: Color(0xFF6F7482),
                              ),
                            ),
                            // search bar
                            SizedBox(
                              height: 48, // Approximate height for positioning
                              child: TextFormField(
                                controller: _clinicController,
                                focusNode: _focusNode,
                                decoration: InputDecoration(
                                  fillColor: const Color(0xFFF8FAFC),
                                  filled: true,
                                  hint: Text(
                                    "Enter clinic name",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w300,
                                      height: 1.5,
                                      color: Color(0xFFB8BCCA),
                                    ),
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            if (_showDropdown)
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color.fromARGB(
                                        255,
                                        0,
                                        0,
                                        0,
                                      ).withValues(alpha: 0.2),
                                      spreadRadius: 1,
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 150),
                                  child: _isLoading
                                      ? const Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: CircularProgressIndicator(
                                              color: Color(0xFF3FA5B1),
                                            ),
                                          ),
                                        )
                                      : _searchResults.isEmpty
                                      ? const Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: Text("Clinic not found"),
                                          ),
                                        )
                                      : Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: _searchResults.map((
                                            clinic,
                                          ) {
                                            return ListTile(
                                              onTap: () {
                                                setState(() {
                                                  if (!_selectedClinics.any(
                                                    (element) =>
                                                        element.id ==
                                                        clinic['id'],
                                                  )) {
                                                    _selectedClinics.add(
                                                      Affiliation(
                                                        id: clinic['id'],
                                                        name: clinic['name'],
                                                        city: clinic['city'],
                                                      ),
                                                    );
                                                  }
                                                  _clinicController.clear();
                                                  _searchResults.clear();
                                                  _showDropdown = false;
                                                });
                                              },
                                              title: Text(
                                                clinic['name'] ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              subtitle: Text(
                                                clinic['id']?.toString() ?? '',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              trailing: ConstrainedBox(
                                                constraints: const BoxConstraints(maxWidth: 100),
                                                child: Text(
                                                  clinic['location'] ?? '',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        ..._selectedClinics.map((clinic) {
                          return Container(
                            padding: EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                width: 1,
                                color: Color(0xFFEDE8E8),
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  offset: Offset(-3, 0),
                                  blurRadius: 18,
                                  color: Color.fromRGBO(10, 53, 71, 0.09),
                                ),
                                BoxShadow(
                                  offset: Offset(3, 4),
                                  blurRadius: 18,
                                  color: Color.fromRGBO(10, 53, 71, 0.09),
                                ),
                              ],
                            ),
                            child: Column(
                              spacing: 10,
                              children: [
                                // 1st row
                                Row(
                                  children: [
                                    // Icon + name/id — Expanded so a long clinic
                                    // name ellipsizes instead of overflowing.
                                    Expanded(
                                      child: Row(
                                        spacing: 10,
                                        children: [
                                          Image(
                                            image: AssetImage(
                                              "assets/images/clinic_logo.png",
                                            ),
                                          ),
                                          // Name and id
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  clinic.name,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                Text(clinic.id.toString()),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        clinic.city,
                                        textAlign: TextAlign.right,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      child: Icon(Icons.delete),
                                      onTap: () {
                                        setState(() {
                                          _selectedClinics.removeWhere(
                                            (selectedClinic) =>
                                                selectedClinic.id == clinic.id,
                                          );
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                // Add Clinic button
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        offset: Offset(-3, 0),
                        blurRadius: 18,
                        color: Color(primaryColor).withValues(alpha: 0.09),
                      ),
                      BoxShadow(
                        offset: Offset(3, 4),
                        blurRadius: 18,
                        color: Color(primaryColor).withValues(alpha: 0.09),
                      ),
                    ],
                  ),
                  child: FilledButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.white),
                      overlayColor: WidgetStatePropertyAll(
                        Colors.black.withValues(alpha: 0.3),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusGeometry.circular(8),
                        ),
                      ),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push<Map<String, dynamic>?>(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AddClinicPopup()),
                      );
                      if (result != null && mounted) {
                        setState(() {
                          if (!_selectedClinics.any((c) => c.id == result['id'])) {
                            _selectedClinics.add(Affiliation(
                              id: result['id'],
                              name: result['name'] ?? '',
                              city: result['city'] ?? '',
                            ));
                          }
                        });
                      }
                    },
                    child: Row(
                      spacing: 20,
                      children: [
                        Icon(Icons.add, color: Colors.black),
                        Text(
                          "Add clinic",
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomButton(
                    text: 'Save and next',
                    height: 36,
                    width: 304,
                    onPressed: _onNext,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.0,
                  ),
                ),
                const SizedBox(height: 8),
                // Finish now — clinic/license/bank are optional to explore the
                // app and can be added later before accepting appointments.
                TextButton(
                  onPressed: _onFinishNow,
                  child: const Text(
                    'Finish for now — add clinic, license & bank later',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF35A5B1),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
