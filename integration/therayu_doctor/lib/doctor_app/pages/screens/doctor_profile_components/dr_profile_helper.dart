import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/time_slot.dart';

/// Helper function to convert Clinics model to ClinicAddress format
List<ClinicAddress>? convertClinicsToClinicAddresses(List<Clinics>? clinics) {
  if (clinics == null || clinics.isEmpty) {
    return null;
  }

  return clinics.asMap().entries.map((entry) {
    final index = entry.key;
    final clinic = entry.value;

    // Use index as a unique ID for pre-loaded clinics
    final id = index + 1; // Start from 1 instead of 0

    // Combine location and name for full address
    final fullAddress = clinic.location ?? clinic.name ?? 'Clinic Address';

    return ClinicAddress(
      id: id,
      name: clinic.name ?? 'Clinic ${index + 1}',
      fullAddress: fullAddress,
    );
  }).toList();
}
