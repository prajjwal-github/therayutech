// ignore_for_file: avoid_redundant_argument_values
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:therayu_doctor/doctor_app/models/clinical_notes_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/doctor_earning_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/graph_data_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/graph_response_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/history_reponse_model.dart';
import 'package:therayu_doctor/doctor_app/models/earning/transaction_history_model.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/exercise_model.dart';
import 'package:therayu_doctor/doctor_app/models/exercise/meditation_model.dart';
import 'package:therayu_doctor/doctor_app/models/medical_assessment/patient_model.dart';
import 'package:therayu_doctor/doctor_app/models/medical_history_model.dart';
import 'package:therayu_doctor/doctor_app/models/patient_profile_model.dart';
import 'package:therayu_doctor/doctor_app/models/physio_profile.dart';
import 'package:therayu_doctor/doctor_app/models/progress_model.dart';
import 'package:therayu_doctor/doctor_app/models/report_document_model.dart';
import 'package:therayu_doctor/doctor_app/models/review_model.dart';
import 'package:therayu_doctor/doctor_app/models/schedule_model.dart';
import 'package:therayu_doctor/doctor_app/models/upcoming_appointments.dart';

// ── Toggle this to switch between demo and live API ──────────────────────────
const bool useDemoData = false;

// ── Dashboard ─────────────────────────────────────────────────────────────────

http.Response demoDashboardResponse() {
  final data = {
    'doctorName': 'Dr. Amit Sharma',
    'profilePicUrl': null,
    'dailyPatientCount': 8,
    'dailyPatientIncrease': 3,
    'dailyAppointmentCount': 6,
    'nextAppointmentTime': DateTime.now()
        .add(const Duration(hours: 1))
        .toIso8601String(),
  };
  return http.Response(jsonEncode(data), 200);
}

// ── Appointments ──────────────────────────────────────────────────────────────

List<Appointment> demoAppointmentsForDate(DateTime date) {
  final today = DateTime.now();
  final isToday = date.year == today.year &&
      date.month == today.month &&
      date.day == today.day;

  if (!isToday) return [];

  return [
    Appointment(
      id: 201,
      patientId: 1,
      patientName: 'Aryan Sharma',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 9, 0),
      duration: 45,
      complaint: 'Low Back Pain',
      status: AppointmentStatus.completed,
      mode: AppointmentMode.inPerson,
      meetingId: '',
    ),
    Appointment(
      id: 202,
      patientId: 2,
      patientName: 'Priya Mehta',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 10, 0),
      duration: 30,
      complaint: 'Cervical Spondylosis',
      status: AppointmentStatus.completed,
      mode: AppointmentMode.online,
      meetingId: 'meet_demo_001',
    ),
    Appointment(
      id: 203,
      patientId: 3,
      patientName: 'Rahul Verma',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 11, 30),
      duration: 45,
      complaint: 'Knee Osteoarthritis',
      status: AppointmentStatus.upcoming,
      mode: AppointmentMode.inPerson,
      meetingId: '',
    ),
    Appointment(
      id: 204,
      patientId: 4,
      patientName: 'Sneha Joshi',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 13, 0),
      duration: 30,
      complaint: 'Frozen Shoulder',
      status: AppointmentStatus.upcoming,
      mode: AppointmentMode.homeVisit,
      meetingId: '',
    ),
    Appointment(
      id: 205,
      patientId: 5,
      patientName: 'Vivek Singh',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 14, 30),
      duration: 45,
      complaint: 'ACL Tear Recovery',
      status: AppointmentStatus.upcoming,
      mode: AppointmentMode.online,
      meetingId: 'meet_demo_002',
    ),
    Appointment(
      id: 206,
      patientId: 1,
      patientName: 'Aryan Sharma',
      patientImageUrl: '',
      appointmentDateTime: DateTime(today.year, today.month, today.day, 16, 0),
      duration: 30,
      complaint: 'Low Back Pain — Follow Up',
      status: AppointmentStatus.upcoming,
      mode: AppointmentMode.inPerson,
      meetingId: '',
    ),
  ];
}

// ── Patient List ──────────────────────────────────────────────────────────────

final List<PatientModel> demoPatients = [
  PatientModel(
    id: '1',
    patientName: 'Aryan Sharma',
    age: '28yrs',
    condition: 'Low Back Pain',
    isNew: false,
    imageUrl: '',
  ),
  PatientModel(
    id: '2',
    patientName: 'Priya Mehta',
    age: '35yrs',
    condition: 'Cervical Spondylosis',
    isNew: true,
    imageUrl: '',
  ),
  PatientModel(
    id: '3',
    patientName: 'Rahul Verma',
    age: '42yrs',
    condition: 'Knee Osteoarthritis',
    isNew: false,
    imageUrl: '',
  ),
  PatientModel(
    id: '4',
    patientName: 'Sneha Joshi',
    age: '55yrs',
    condition: 'Frozen Shoulder',
    isNew: true,
    imageUrl: '',
  ),
  PatientModel(
    id: '5',
    patientName: 'Vivek Singh',
    age: '31yrs',
    condition: 'ACL Tear Recovery',
    isNew: false,
    imageUrl: '',
  ),
  PatientModel(
    id: '6',
    patientName: 'Kavya Reddy',
    age: '48yrs',
    condition: 'Tennis Elbow',
    isNew: true,
    imageUrl: '',
  ),
  PatientModel(
    id: '7',
    patientName: 'Mohan Das',
    age: '62yrs',
    condition: 'Hip Replacement Recovery',
    isNew: false,
    imageUrl: '',
  ),
];

// ── Patient Profile ───────────────────────────────────────────────────────────

PatientProfileModel demoPatientProfile(int userId) {
  final names = {
    1: 'Aryan Sharma',
    2: 'Priya Mehta',
    3: 'Rahul Verma',
    4: 'Sneha Joshi',
    5: 'Vivek Singh',
    6: 'Kavya Reddy',
    7: 'Mohan Das',
  };
  final conditions = {
    1: 'Low Back Pain',
    2: 'Cervical Spondylosis',
    3: 'Knee Osteoarthritis',
    4: 'Frozen Shoulder',
    5: 'ACL Tear Recovery',
    6: 'Tennis Elbow',
    7: 'Hip Replacement Recovery',
  };
  final ages = {1: 28, 2: 35, 3: 42, 4: 55, 5: 31, 6: 48, 7: 62};
  final genders = {1: 'Male', 2: 'Female', 3: 'Male', 4: 'Female', 5: 'Male', 6: 'Female', 7: 'Male'};

  final name = names[userId] ?? 'Demo Patient';
  final condition = conditions[userId] ?? 'Physiotherapy';
  final age = ages[userId] ?? 30;
  final gender = genders[userId] ?? 'Male';

  return PatientProfileModel(
    patientId: userId,
    patientFullName: name,
    age: age,
    gender: gender,
    profilePicUrl: null,
    lastVisit: DateTime(2026, 5, 18),
    chiefComplaints: condition,
    otherComplaints: 'Mild associated stiffness',
    pastSurgeryName: 'None',
    familyDisease: 'Hypertension (Father)',
    allergies: 'None reported',
    lifestyleFactors: const [
      'Diet: Balanced vegetarian',
      'Sleep: 6–7 hours/night',
      'Appetite: Normal',
    ],
    occupation: 'Software Engineer',
    romSiteOfPain: 'Primary site of complaint',
    painLevel: 5,
    painCharacteristics: const [
      'Dull, aching pain',
      'Worsens with: prolonged activity',
      'Morning stiffness present',
    ],
    functionalLimitation: 'Moderate limitation in daily activities',
    specialTestFindings: 'Mild antalgic gait observed',
    treatmentGoal: 'Reduce pain to 2/10, restore full ROM, return to normal activity',
    treatmentTimeline: '2026-03-10 → 2026-06-10',
    appointments: _demoAppointments(),
    paymentSummary: PaymentSummaryModel(
      totalAmount: 7500,
      totalPaidAmount: 6000,
      totalPendingAmount: 1500,
      lastPaymentDate: DateTime(2026, 5, 18),
      totalAppointments: 5,
      totalPaidTransactions: 4,
      totalPendingTransactions: 1,
    ),
    paymentHistory: [
      PaymentHistoryModel(
        transactionDate: DateTime(2026, 5, 18),
        amount: 1500,
        paymentStatus: 'PENDING',
        paymentMethod: 'CASH',
      ),
      PaymentHistoryModel(
        transactionDate: DateTime(2026, 4, 21),
        amount: 1500,
        paymentStatus: 'COMPLETED',
        paymentMethod: 'UPI',
      ),
      PaymentHistoryModel(
        transactionDate: DateTime(2026, 4, 7),
        amount: 1500,
        paymentStatus: 'COMPLETED',
        paymentMethod: 'UPI',
      ),
      PaymentHistoryModel(
        transactionDate: DateTime(2026, 3, 24),
        amount: 1500,
        paymentStatus: 'COMPLETED',
        paymentMethod: 'CASH',
      ),
      PaymentHistoryModel(
        transactionDate: DateTime(2026, 3, 10),
        amount: 1500,
        paymentStatus: 'COMPLETED',
        paymentMethod: 'CASH',
      ),
    ],
  );
}

List<AppointmentModel> _demoAppointments() => [
  AppointmentModel(
    appointmentId: 101,
    appointmentDateTime: DateTime(2026, 3, 10),
    diet: 'Anti-inflammatory diet: reduce processed foods, increase leafy greens and omega-3.',
    lifestyle: 'Avoid prolonged sitting. Use lumbar support. Walk 20 min/day.',
    exercises: [
      ExerciseDetailModel(exerciseId: 1, exerciseName: 'Cat-Cow Stretch', imageUrl: null, duration: 10, reps: 15),
      ExerciseDetailModel(exerciseId: 2, exerciseName: 'Pelvic Tilts', imageUrl: null, duration: null, reps: 20),
      ExerciseDetailModel(exerciseId: 3, exerciseName: 'Knee-to-Chest Stretch', imageUrl: null, duration: 8, reps: 10),
    ],
  ),
  AppointmentModel(
    appointmentId: 102,
    appointmentDateTime: DateTime(2026, 3, 24),
    diet: 'Continue anti-inflammatory diet. Add turmeric milk before bed.',
    lifestyle: 'Begin 10 min morning walk. Avoid lifting >5 kg.',
    exercises: [
      ExerciseDetailModel(exerciseId: 1, exerciseName: 'Cat-Cow Stretch', imageUrl: null, duration: 10, reps: 15),
      ExerciseDetailModel(exerciseId: 4, exerciseName: 'Bird-Dog Exercise', imageUrl: null, duration: null, reps: 12),
      ExerciseDetailModel(exerciseId: 5, exerciseName: 'Bridges', imageUrl: null, duration: null, reps: 15),
    ],
  ),
  AppointmentModel(
    appointmentId: 103,
    appointmentDateTime: DateTime(2026, 4, 7),
    diet: 'Maintain diet. Increase water intake to 3L/day.',
    lifestyle: 'Increase walk to 20 min twice daily.',
    exercises: [
      ExerciseDetailModel(exerciseId: 4, exerciseName: 'Bird-Dog Exercise', imageUrl: null, duration: null, reps: 15),
      ExerciseDetailModel(exerciseId: 5, exerciseName: 'Bridges', imageUrl: null, duration: null, reps: 20),
      ExerciseDetailModel(exerciseId: 7, exerciseName: 'Side Plank', imageUrl: null, duration: 15, reps: null),
    ],
  ),
  AppointmentModel(
    appointmentId: 104,
    appointmentDateTime: DateTime(2026, 4, 21),
    diet: 'Continue existing diet plan.',
    lifestyle: 'Graduated return to light gym activity.',
    exercises: [
      ExerciseDetailModel(exerciseId: 5, exerciseName: 'Bridges', imageUrl: null, duration: null, reps: 25),
      ExerciseDetailModel(exerciseId: 7, exerciseName: 'Side Plank', imageUrl: null, duration: 20, reps: null),
      ExerciseDetailModel(exerciseId: 9, exerciseName: 'Dead Bug Exercise', imageUrl: null, duration: null, reps: 12),
    ],
  ),
  AppointmentModel(
    appointmentId: 105,
    appointmentDateTime: DateTime(2026, 5, 18),
    diet: 'Add protein-rich foods for muscle recovery.',
    lifestyle: 'Can resume regular walking. Posture check every 30 min.',
    exercises: [
      ExerciseDetailModel(exerciseId: 9, exerciseName: 'Dead Bug Exercise', imageUrl: null, duration: null, reps: 15),
      ExerciseDetailModel(exerciseId: 10, exerciseName: 'Prone Back Extension', imageUrl: null, duration: null, reps: 20),
      ExerciseDetailModel(exerciseId: 11, exerciseName: 'Romanian Deadlift (bodyweight)', imageUrl: null, duration: null, reps: 12),
    ],
  ),
];

// ── Medical History ───────────────────────────────────────────────────────────

final MedicalHistoryModel demoMedicalHistory = MedicalHistoryModel(
  primaryIssue: 'Low Back Pain (Mechanical)',
  associatedCondition: 'Radiating pain to left leg (L4–L5 disc bulge)',
  surgicalHistory: 'None',
  familyDisease: 'Hypertension (Father)',
  lifestyleFactors: const [
    'Diet: Balanced vegetarian',
    'Sleep: 6–7 hours/night',
    'Appetite: Normal',
    'Occupation: Software Engineer (sedentary)',
  ],
  reports: [
    ReportInfo(
      reportId: 1,
      reportName: 'MRI Lumbar Spine (Feb 2026)',
      documentUrl: null,
      reportDate: '15 Feb 2026',
    ),
    ReportInfo(
      reportId: 2,
      reportName: 'X-Ray Spine (Jan 2026)',
      documentUrl: null,
      reportDate: '8 Jan 2026',
    ),
  ],
);

// ── Progress ──────────────────────────────────────────────────────────────────

final ProgressModel demoProgress = ProgressModel(
  physiotherapy: PhysiotherapyProgress(
    painLevel: 3,
    mobility: '75%',
    painReductionPercentage: 50,
    prevPainLevel: 6,
    prevMobility: '45%',
    forwardBend: '70°',
    prevForwardBend: '30°',
    backwardBend: '20°',
    prevBackwardBend: '10°',
    progress: 'Significant improvement in lumbar ROM. Pain reduced from 6/10 to 3/10 over 10 weeks.',
    functionalActivity: 'Can sit >60 min with lumbar support. Daily activities without major limitation.',
    lastWeekDateRange: '12 May – 18 May 2026',
    lastWeekPainLevel: 3,
    lastWeekMobility: '75%',
    focus: 'Core stabilisation and endurance training',
    improvement: 'Reduced morning stiffness, improved forward bend from 60° to 70°',
    painLevelHistory: [
      PainLevelPoint(date: 'Mar 10', painLevel: 6),
      PainLevelPoint(date: 'Mar 24', painLevel: 5),
      PainLevelPoint(date: 'Apr 7', painLevel: 4),
      PainLevelPoint(date: 'Apr 21', painLevel: 4),
      PainLevelPoint(date: 'May 18', painLevel: 3),
    ],
  ),
);

// ── Clinical Notes (per appointmentId) ───────────────────────────────────────

ClinicalNotesModel? demoClinicalNotes(int appointmentId) {
  final notes = <int, ClinicalNotesModel>{
    101: ClinicalNotesModel(
      reportId: 1001, userId: 1, drId: 1, appointmentId: 101,
      comment: 'Patient presents with chronic low back pain of 3 months. MRI shows L4-L5 disc bulge. '
          'Pain 6/10 at rest, 8/10 on movement. Commenced physiotherapy.',
      recommendedExercises: 'Cat-Cow, Pelvic Tilts, Knee-to-Chest. Perform twice daily.',
      recommendedTests: 'EMG/NCV if radiculopathy worsens.',
    ),
    102: ClinicalNotesModel(
      reportId: 1002, userId: 1, drId: 1, appointmentId: 102,
      comment: 'Good compliance with home program. Pain 5/10. Forward bend improved to 45°.',
      recommendedExercises: 'Bird-Dog, Bridges, Lumbar Rotation. Twice daily.',
      recommendedTests: null,
    ),
    103: ClinicalNotesModel(
      reportId: 1003, userId: 1, drId: 1, appointmentId: 103,
      comment: 'Pain 4/10. Forward flexion 60°. Introduced side plank for lateral stability.',
      recommendedExercises: 'Bird-Dog, Bridges, Side Plank, Hip Flexor Stretch. Once daily.',
      recommendedTests: null,
    ),
    104: ClinicalNotesModel(
      reportId: 1004, userId: 1, drId: 1, appointmentId: 104,
      comment: 'Excellent progress. Pain 4/10 bad days, 2/10 good days. Cleared for light gym.',
      recommendedExercises: 'Bridges, Side Plank, Dead Bug, Prone Extension. Once daily.',
      recommendedTests: null,
    ),
    105: ClinicalNotesModel(
      reportId: 1005, userId: 1, drId: 1, appointmentId: 105,
      comment: 'Pain 3/10. Functional capacity significantly restored. Progressing to maintenance phase.',
      recommendedExercises: 'Dead Bug, Prone Extension, Bodyweight Deadlift. 3x/week.',
      recommendedTests: null,
    ),
  };
  return notes[appointmentId];
}

// ── Doctor Profile ────────────────────────────────────────────────────────────

final PhysioProfile demoPhysioProfile = PhysioProfile(
  drId: 1,
  profilePic: null,
  fullName: 'Dr. Amit Sharma',
  email: 'amit.sharma@therayu.com',
  experience: 8,
  specialisation: 'Physiotherapy',
  qualification: 'BPT, MPT (Orthopaedics)',
  college: 'KEM Hospital, Mumbai',
  rating: 5,
  languagesSpoken: 'English, Hindi, Marathi',
  address: [],
  clinics: [
    Clinics(name: 'Therayu Wellness Clinic', location: 'Andheri West, Mumbai'),
    Clinics(name: 'City Physio Centre', location: 'Bandra, Mumbai'),
  ],
  availableTimeSlot: [],
);

// ── Reviews ───────────────────────────────────────────────────────────────────

final FeedBackModel demoFeedback = FeedBackModel(
  content: [
    ReviewModel(
      userName: 'Aryan Sharma',
      comment: 'Excellent treatment plan! My back pain reduced significantly within 3 sessions.',
      rating: 5.0,
      profilePicture: '',
    ),
    ReviewModel(
      userName: 'Priya Mehta',
      comment: 'Very professional and knowledgeable. Explains each exercise clearly.',
      rating: 5.0,
      profilePicture: '',
    ),
    ReviewModel(
      userName: 'Rahul Verma',
      comment: 'Good sessions overall. Helped a lot with my knee pain. Would recommend.',
      rating: 4.0,
      profilePicture: '',
    ),
    ReviewModel(
      userName: 'Sneha Joshi',
      comment: 'I joined for shoulder pain and improvement is clearly visible within a month.',
      rating: 4.5,
      profilePicture: '',
    ),
    ReviewModel(
      userName: 'Vivek Singh',
      comment: 'Highly skilled doctor. ACL recovery program was perfectly structured.',
      rating: 5.0,
      profilePicture: '',
    ),
  ],
  pageable: PageAbleModel(
    pageNumber: 0,
    pageSize: 10,
    sort: SortModel(unsorted: true, sorted: false, empty: true),
    offset: 0,
    paged: true,
    unpaged: false,
  ),
  totalPages: 1,
  totalElements: 5,
  last: true,
  numberOfElements: 5,
  size: 10,
  number: 0,
  sort: SortModel(unsorted: true, sorted: false, empty: true),
  first: true,
  empty: false,
);

// ── Earnings ──────────────────────────────────────────────────────────────────

DoctorEarningsModel demoEarnings(String period) {
  final weeklyData = [
    GraphDataModel(label: 'Mon', amount: 3000),
    GraphDataModel(label: 'Tue', amount: 4500),
    GraphDataModel(label: 'Wed', amount: 3000),
    GraphDataModel(label: 'Thu', amount: 6000),
    GraphDataModel(label: 'Fri', amount: 4500),
    GraphDataModel(label: 'Sat', amount: 7500),
    GraphDataModel(label: 'Sun', amount: 1500),
  ];
  final monthlyData = [
    GraphDataModel(label: 'Week 1', amount: 18000),
    GraphDataModel(label: 'Week 2', amount: 22500),
    GraphDataModel(label: 'Week 3', amount: 19500),
    GraphDataModel(label: 'Week 4', amount: 24000),
  ];

  return DoctorEarningsModel(
    earningGraph: GraphResponseModel(
      period: period,
      data: period == 'MONTHLY' ? monthlyData : weeklyData,
    ),
    history: DoctorEarningsHistoryResponseModel(
      transactions: [
        TransactionHistoryModel(date: DateTime(2026, 5, 18), name: 'Aryan Sharma', amount: 1500, status: 'PENDING'),
        TransactionHistoryModel(date: DateTime(2026, 5, 17), name: 'Vivek Singh', amount: 1500, status: 'COMPLETED'),
        TransactionHistoryModel(date: DateTime(2026, 5, 16), name: 'Sneha Joshi', amount: 1500, status: 'COMPLETED'),
        TransactionHistoryModel(date: DateTime(2026, 5, 15), name: 'Rahul Verma', amount: 1500, status: 'COMPLETED'),
        TransactionHistoryModel(date: DateTime(2026, 5, 14), name: 'Priya Mehta', amount: 1500, status: 'COMPLETED'),
        TransactionHistoryModel(date: DateTime(2026, 5, 13), name: 'Kavya Reddy', amount: 1500, status: 'COMPLETED'),
        TransactionHistoryModel(date: DateTime(2026, 5, 12), name: 'Mohan Das', amount: 1500, status: 'COMPLETED'),
      ],
    ),
  );
}

// ── Exercise Library ──────────────────────────────────────────────────────────

final List<ExerciseModel> demoExercises = [
  ExerciseModel(id: 1, name: 'Cat-Cow Stretch', conditions: 'Low Back Pain', description: 'Spinal mobility exercise performed on hands and knees.', duration: 10, reps: 15),
  ExerciseModel(id: 2, name: 'Pelvic Tilts', conditions: 'Low Back Pain', description: 'Strengthens core and relieves lumbar pressure.', duration: null, reps: 20),
  ExerciseModel(id: 3, name: 'Knee-to-Chest Stretch', conditions: 'Low Back Pain', description: 'Stretches the lower back and hip flexors.', duration: 8, reps: 10),
  ExerciseModel(id: 4, name: 'Bird-Dog Exercise', conditions: 'Low Back Pain', description: 'Core stabilisation exercise improving balance and posture.', duration: null, reps: 12),
  ExerciseModel(id: 5, name: 'Bridges', conditions: 'Low Back Pain,Knee Osteoarthritis', description: 'Strengthens glutes and lower back muscles.', duration: null, reps: 15),
  ExerciseModel(id: 6, name: 'Cervical Retraction', conditions: 'Cervical Spondylosis', description: 'Chin tuck exercise to correct forward head posture.', duration: null, reps: 15),
  ExerciseModel(id: 7, name: 'Side Plank', conditions: 'Low Back Pain', description: 'Lateral core strengthening exercise.', duration: 20, reps: null),
  ExerciseModel(id: 8, name: 'Hip Flexor Stretch', conditions: 'Low Back Pain,ACL Tear Recovery', description: 'Stretches tight hip flexors caused by prolonged sitting.', duration: 10, reps: null),
  ExerciseModel(id: 9, name: 'Dead Bug Exercise', conditions: 'Low Back Pain', description: 'Advanced core stabilisation with opposite limb extension.', duration: null, reps: 12),
  ExerciseModel(id: 10, name: 'Prone Back Extension', conditions: 'Low Back Pain', description: 'Strengthens the erector spinae muscles.', duration: null, reps: 15),
  ExerciseModel(id: 11, name: 'Terminal Knee Extension', conditions: 'ACL Tear Recovery,Knee Osteoarthritis', description: 'Strengthens the quadriceps in the final degrees of knee extension.', duration: null, reps: 20),
  ExerciseModel(id: 12, name: 'Pendulum Shoulder Exercise', conditions: 'Frozen Shoulder', description: 'Gravity-assisted shoulder mobility exercise.', duration: 5, reps: null),
  ExerciseModel(id: 13, name: 'Wrist Extensor Stretch', conditions: 'Tennis Elbow', description: 'Stretches the forearm extensors to reduce elbow pain.', duration: 30, reps: null),
  ExerciseModel(id: 14, name: 'Eccentric Wrist Curl', conditions: 'Tennis Elbow', description: 'Strengthens wrist extensors eccentrically.', duration: null, reps: 15),
  ExerciseModel(id: 15, name: 'Quad Sets', conditions: 'Knee Osteoarthritis,ACL Tear Recovery', description: 'Isometric quadriceps strengthening exercise.', duration: null, reps: 20),
];

// ── Meditation / Yoga Library ────────────────────────────────────────────────

final List<MeditationModel> demoMeditations = [
  MeditationModel(
    id: 1, name: 'Anulom Vilom', type: 'Pranayama', category: 'Breathing',
    level: 'Beginner', duration: 4,
    description: 'Alternate nostril breathing that balances the nervous system and reduces stress.',
    steps: '1. Sit in a comfortable position.\n2. Close right nostril with thumb, inhale through left.\n3. Close left nostril, exhale through right.\n4. Inhale through right, then exhale through left.\n5. Repeat for 4–10 minutes.',
    frequency: 'Daily', contraindications: 'Avoid during severe respiratory illness.',
  ),
  MeditationModel(
    id: 2, name: 'Bhramari Pranayama', type: 'Pranayama', category: 'Breathing',
    level: 'Beginner', duration: 5,
    description: 'Humming bee breath that calms the mind and reduces anxiety.',
    steps: '1. Sit comfortably with eyes closed.\n2. Place index fingers on ears.\n3. Inhale deeply through nose.\n4. Exhale with a humming sound.\n5. Repeat 5–10 times.',
    frequency: 'Daily', contraindications: 'Avoid during ear infections.',
  ),
  MeditationModel(
    id: 3, name: 'Tadasana', type: 'Asana', category: 'Standing Postures',
    level: 'Beginner', duration: 2,
    description: 'Mountain pose — the foundation of all standing postures, improves posture and balance.',
    steps: '1. Stand with feet together.\n2. Distribute weight evenly.\n3. Engage thighs, lift kneecaps.\n4. Elongate spine, relax shoulders.\n5. Hold for 30–60 seconds.',
    frequency: 'Daily',
  ),
  MeditationModel(
    id: 4, name: 'Setu Bandhasana', type: 'Asana', category: 'Backbends',
    level: 'Beginner', duration: 3,
    description: 'Bridge pose — strengthens the back, glutes and opens the chest.',
    steps: '1. Lie on back, knees bent, feet flat.\n2. Press feet into floor.\n3. Lift hips toward ceiling.\n4. Clasp hands under back.\n5. Hold 30 seconds, release gently.',
    frequency: '5x/week', contraindications: 'Avoid with severe neck injury.',
  ),
  MeditationModel(
    id: 5, name: 'Kapalbhati', type: 'Pranayama', category: 'Breathing',
    level: 'Intermediate', duration: 5,
    description: 'Skull shining breath — energising technique that detoxifies and strengthens the core.',
    steps: '1. Sit with spine erect.\n2. Take a deep inhale.\n3. Exhale forcefully through nose, contracting abdomen.\n4. Inhale passively.\n5. Continue at steady pace for 1–3 minutes.',
    frequency: 'Daily', contraindications: 'Avoid during pregnancy or hernia.',
  ),
];

// ── Patient Reports ───────────────────────────────────────────────────────────

final List<ReportDocumentModel> demoReports = [
  ReportDocumentModel(
    reportId: 1, reportName: 'MRI Lumbar Spine', documentUrl: null,
    documentCategory: 'Radiology', type: 'MRI Report',
    verifiedByDoctor: true, patientId: 1,
    patientName: 'Aryan Sharma', patientProfilePicUrl: null,
  ),
  ReportDocumentModel(
    reportId: 2, reportName: 'X-Ray Spine', documentUrl: null,
    documentCategory: 'Radiology', type: 'X-Ray Report',
    verifiedByDoctor: false, patientId: 1,
    patientName: 'Aryan Sharma', patientProfilePicUrl: null,
  ),
  ReportDocumentModel(
    reportId: 3, reportName: 'Blood Report', documentUrl: null,
    documentCategory: 'Pathology', type: 'Blood Test',
    verifiedByDoctor: true, patientId: 2,
    patientName: 'Priya Mehta', patientProfilePicUrl: null,
  ),
  ReportDocumentModel(
    reportId: 4, reportName: 'MRI Cervical Spine', documentUrl: null,
    documentCategory: 'Radiology', type: 'MRI Report',
    verifiedByDoctor: false, patientId: 2,
    patientName: 'Priya Mehta', patientProfilePicUrl: null,
  ),
  ReportDocumentModel(
    reportId: 5, reportName: 'Knee X-Ray', documentUrl: null,
    documentCategory: 'Radiology', type: 'X-Ray Report',
    verifiedByDoctor: true, patientId: 3,
    patientName: 'Rahul Verma', patientProfilePicUrl: null,
  ),
];

// ── Patient Schedule ──────────────────────────────────────────────────────────

List<ScheduleModel> demoSchedule(int userId) {
  final today = DateTime.now();
  return [
    ScheduleModel(
      title: 'Physiotherapy Session',
      name: 'Dr. Amit Sharma',
      role: 'Doctor',
      appointmentStatus: 'SCHEDULED',
      appointmentDate: DateTime(today.year, today.month, today.day + 2, 10, 0).toIso8601String(),
      mode: 'IN_PERSON',
      meetingId: null,
    ),
    ScheduleModel(
      title: 'Follow-Up Consultation',
      name: 'Dr. Amit Sharma',
      role: 'Doctor',
      appointmentStatus: 'SCHEDULED',
      appointmentDate: DateTime(today.year, today.month, today.day + 7, 14, 30).toIso8601String(),
      mode: 'ONLINE',
      meetingId: 'meet_demo_003',
    ),
  ];
}
