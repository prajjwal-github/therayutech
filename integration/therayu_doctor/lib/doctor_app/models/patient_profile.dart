class PatientProfile {
  late int? id;
  late String? patientName;
  late String? weight;
  late int? age;
  late String? sex;
  late String? patientId;
  late String? condition;
  late DateTime? lastVisit;

  // Health Overview tab
  //medical history
  late String? associatedCondition;
  late List<String>? surgicalHistory;
  late List<String>? allergies;
  late List<String>? lifestyleFactors;
  late List<PreviousReports>? previousReports;

  //assessment summary
  late String? suspectedDiagnosis;
  late int? painLevel;
  late List<String>? painCharacteristics;
  late String? functionalLimitation;
  late String? specialTestFindings;

  //Treatment Plan tab
  //exercise and treatment analysis
  late String? treatmentGoals;
  late String? timeLine;
  late List<int>? exercisesAlloted;
  late List<int>? pastSessions;

  //Progress Update tab

  //Payment Status tab

  PatientProfile();
}

class PreviousReports {
  late String id;
  late String name;

  PreviousReports();
}
