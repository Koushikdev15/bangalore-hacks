import 'dart:math';
import '../models/models.dart';

class MockDataService {
  static final Random _random = Random();

  static List<double> generate7DayRiskTrend() {
    return [42, 38, 45, 52, 48, 35, 32].map((e) => e.toDouble()).toList();
  }

  static List<PatientModel> getMockPatients() {
    return [
      PatientModel(
        patientId: 'p001',
        firstName: 'Arjun',
        lastName: 'Sharma',
        email: 'arjun@email.com',
        phoneNumber: '+91 98765 43210',
        gender: 'Male',
        assignedDoctorId: 'doc001',
        medicalRecordName: 'Knee Replacement',
        surgeryType: 'Total Knee Arthroplasty',
        emergencyContactName: 'Priya Sharma',
        emergencyContactPhone: '+91 98765 43211',
        latestRiskScore: 72.0,
        riskLevel: 'high',
      ),
      PatientModel(
        patientId: 'p002',
        firstName: 'Meera',
        lastName: 'Nair',
        email: 'meera@email.com',
        phoneNumber: '+91 87654 32109',
        gender: 'Female',
        assignedDoctorId: 'doc001',
        medicalRecordName: 'Hip Replacement',
        surgeryType: 'Total Hip Arthroplasty',
        emergencyContactName: 'Rajan Nair',
        emergencyContactPhone: '+91 87654 32110',
        latestRiskScore: 28.0,
        riskLevel: 'low',
      ),
      PatientModel(
        patientId: 'p003',
        firstName: 'Vijay',
        lastName: 'Kumar',
        email: 'vijay@email.com',
        phoneNumber: '+91 76543 21098',
        gender: 'Male',
        assignedDoctorId: 'doc001',
        medicalRecordName: 'Spinal Surgery',
        surgeryType: 'Lumbar Fusion',
        emergencyContactName: 'Lakshmi Kumar',
        emergencyContactPhone: '+91 76543 21099',
        latestRiskScore: 55.0,
        riskLevel: 'moderate',
      ),
      PatientModel(
        patientId: 'p004',
        firstName: 'Pooja',
        lastName: 'Patel',
        email: 'pooja@email.com',
        phoneNumber: '+91 65432 10987',
        gender: 'Female',
        assignedDoctorId: 'doc001',
        medicalRecordName: 'Appendectomy',
        surgeryType: 'Laparoscopic Surgery',
        emergencyContactName: 'Suresh Patel',
        emergencyContactPhone: '+91 65432 10988',
        latestRiskScore: 18.0,
        riskLevel: 'low',
      ),
      PatientModel(
        patientId: 'p005',
        firstName: 'Rahul',
        lastName: 'Verma',
        email: 'rahul@email.com',
        phoneNumber: '+91 54321 09876',
        gender: 'Male',
        assignedDoctorId: 'doc001',
        medicalRecordName: 'Cardiac Surgery',
        surgeryType: 'Coronary Bypass',
        emergencyContactName: 'Sunita Verma',
        emergencyContactPhone: '+91 54321 09877',
        latestRiskScore: 65.0,
        riskLevel: 'moderate',
      ),
    ];
  }

  static List<ChatMessage> getMockMessages(String patientId, String doctorId) {
    final now = DateTime.now();
    return [
      ChatMessage(
        messageId: 'm001',
        senderId: doctorId,
        senderType: 'doctor',
        receiverId: patientId,
        messageText: 'Good morning! Your check-in results from yesterday look promising. The wound is healing well. Keep following the prescribed medication schedule.',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
      ChatMessage(
        messageId: 'm002',
        senderId: patientId,
        senderType: 'patient',
        receiverId: doctorId,
        messageText: 'Thank you, Doctor. I have been experiencing mild discomfort around the knee area. Should I be concerned?',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
        isRead: true,
      ),
      ChatMessage(
        messageId: 'm003',
        senderId: doctorId,
        senderType: 'doctor',
        receiverId: patientId,
        messageText: 'Some mild discomfort is expected at this stage. However, please monitor for any increase in swelling or fever. Your AI analysis shows moderate risk today - please submit today\'s check-in as soon as possible.',
        timestamp: now.subtract(const Duration(hours: 1)),
        isRead: true,
      ),
      ChatMessage(
        messageId: 'm004',
        senderId: patientId,
        senderType: 'patient',
        receiverId: doctorId,
        messageText: 'I will do the check-in right away. Also, can we schedule a follow-up appointment this week?',
        timestamp: now.subtract(const Duration(minutes: 30)),
        isRead: false,
      ),
    ];
  }

  static WoundAnalysis simulateWoundAnalysis(int painLevel, bool hasDischarge, bool swelling) {
    // Generate simulated image/video analysis values based on reported symptoms
    final baseRisk = (painLevel / 10) + (hasDischarge ? 0.3 : 0.0) + (swelling ? 0.2 : 0.0);
    final riskMultiplier = baseRisk.clamp(0.1, 1.0);
    
    // Depth: 0.1cm - 2.5cm
    final depth = _random.nextDouble() * 2.4 + 0.1;
    // Redness: 5% - 85%
    final redness = _random.nextDouble() * 30 + (riskMultiplier * 50);
    // Granulation (healing tissue): 15% - 95% (inverse to risk)
    final granulation = _random.nextDouble() * 20 + ((1 - riskMultiplier) * 75);
    // Healing Score: 1-10
    final healingScore = (granulation / 10) + _random.nextDouble();
    // Visual Risk Index: 0-100
    final visualRiskIndex = (redness * 0.4) + (depth * 10) + ((10 - healingScore) * 5);

    return WoundAnalysis(
      depth: (depth * 10).roundToDouble() / 10,
      redness: redness.clamp(0.0, 100.0).roundToDouble(),
      granulation: granulation.clamp(0.0, 100.0).roundToDouble(),
      healingScore: healingScore.clamp(1.0, 10.0),
      visualRiskIndex: visualRiskIndex.clamp(0.0, 100.0),
    );
  }

  static GaitAnalysis getMockGaitAnalysis() {
    return GaitAnalysis(
      strideLength: 0.8 + (_random.nextDouble() * 0.4),
      stepTime: 1.0 + (_random.nextDouble() * 0.5),
      cadence: 80.0 + (_random.nextDouble() * 30.0),
    );
  }

  static VoiceAnalysis simulateVoiceAnalysis(int userPainLevel) {
    // Generate simulated audio analysis values based on reported pain
    final double baseStress = userPainLevel * 10.0;
    
    // ML inferred pain level usually correlates with stated pain
    final mlPain = (userPainLevel + (_random.nextInt(3) - 1)).clamp(1, 10);
    // Stress Index
    final stressIndex = baseStress + (_random.nextDouble() * 10.0 - 5.0);
    
    // MFCC feature labeling
    final mfccLabels = ['Normal baseline', 'Slight tremors', 'High freq stress', 'Low freq fatigue', 'Severe stress markers'];
    final mfccFeatures = mfccLabels[(mlPain / 2).floor().clamp(0, 4)];
    
    // Jitter: 0.1% - 3.5%
    final jitter = (0.1 + (mlPain * 0.3) + _random.nextDouble() * 0.5).clamp(0.1, 3.5);
    
    // Audio Risk Index: 0-100
    final audioRiskIndex = (stressIndex * 0.6) + (mlPain * 4) + (jitter * 5);

    return VoiceAnalysis(
      painLevel: mlPain,
      stressIndex: stressIndex.clamp(0.0, 100.0),
      mfccFeatures: mfccFeatures,
      vocalJitter: (jitter * 100).roundToDouble() / 100, // 2 decimal places
      audioRiskIndex: audioRiskIndex.clamp(0.0, 100.0),
    );
  }

  static List<AppointmentModel> getMockAppointments(String userId, bool isDoctor) {
    final now = DateTime.now();
    return [
      AppointmentModel(
        appointmentId: 'apt001',
        patientId: 'p001',
        doctorId: 'doc001',
        patientName: 'Arjun Sharma',
        doctorName: 'Dr. Kavya Reddy',
        appointmentDate: now.add(const Duration(days: 2)),
        appointmentTime: '10:00 AM',
        status: 'scheduled',
        notes: 'Follow-up for knee replacement recovery',
      ),
      AppointmentModel(
        appointmentId: 'apt002',
        patientId: 'p003',
        doctorId: 'doc001',
        patientName: 'Vijay Kumar',
        doctorName: 'Dr. Kavya Reddy',
        appointmentDate: now.add(const Duration(days: 4)),
        appointmentTime: '2:30 PM',
        status: 'scheduled',
        notes: 'Spinal surgery post-op review',
      ),
    ];
  }

  static List<Map<String, dynamic>> getEmergencyContacts() {
    return [
      {'name': 'Apollo Hospital Emergency', 'phone': '1800-123-4567', 'type': 'hospital', 'distance': '2.3 km'},
      {'name': 'Manipal Hospital', 'phone': '1800-234-5678', 'type': 'hospital', 'distance': '3.5 km'},
      {'name': 'Fortis Hospital', 'phone': '1800-345-6789', 'type': 'hospital', 'distance': '4.1 km'},
      {'name': 'Columbia Asia Hospital', 'phone': '1800-456-7890', 'type': 'hospital', 'distance': '5.2 km'},
      {'name': 'Aster CMI Hospital', 'phone': '1800-567-8901', 'type': 'hospital', 'distance': '6.0 km'},
      {'name': 'National Ambulance Service', 'phone': '108', 'type': 'ambulance', 'distance': null},
      {'name': 'ZIQITZA Ambulance', 'phone': '1800-889-5555', 'type': 'ambulance', 'distance': null},
      {'name': 'Bangalore Emergency Medical', 'phone': '112', 'type': 'ambulance', 'distance': null},
      {'name': 'Narayana Health Emergency', 'phone': '1800-678-9012', 'type': 'hospital', 'distance': '7.2 km'},
      {'name': 'BGS Gleneagles Hospital', 'phone': '1800-789-0123', 'type': 'hospital', 'distance': '8.5 km'},
    ];
  }
}
