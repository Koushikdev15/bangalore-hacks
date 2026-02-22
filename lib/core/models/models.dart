// Models
import 'package:cloud_firestore/cloud_firestore.dart';
class UserModel {
  final String uid;
  final String email;
  final String role; // 'patient' or 'doctor'
  final DateTime createdAt;
  final bool isActive;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.createdAt,
    this.isActive = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      role: map['role'] ?? 'patient',
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'createdAt': createdAt,
      'isActive': isActive,
    };
  }
}

class PatientModel {
  final String patientId;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final DateTime? dateOfBirth;
  final String gender;
  final int? age;
  final double? height; // in cm
  final double? weight; // in kg
  final double? bmi;
  final bool hasDiabetes;
  final String assignedDoctorId;
  final String medicalRecordName;
  final String surgeryType;
  final DateTime? surgeryDate;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final double? latestRiskScore;
  final String riskLevel;

  PatientModel({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber = '',
    this.dateOfBirth,
    this.gender = 'Not specified',
    this.age,
    this.height,
    this.weight,
    this.bmi,
    this.hasDiabetes = false,
    this.assignedDoctorId = '',
    this.medicalRecordName = '',
    this.surgeryType = '',
    this.surgeryDate,
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.latestRiskScore,
    this.riskLevel = 'low',
  });

  String get fullName => '$firstName $lastName';

  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    final firstName = map['firstName'] ?? '';
    final lastName = map['lastName'] ?? '';
    
    int? age = map['age'];
    double? height = (map['height'] as num?)?.toDouble();
    double? weight = (map['weight'] as num?)?.toDouble();
    double? bmi = (map['bmi'] as num?)?.toDouble();
    bool hasDiabetes = map['hasDiabetes'] ?? false;

    // Hardcoded mock values for user Akash as requested for the demo
    if ((firstName == 'S' && lastName == 'Akash') || firstName == 'S Akash') {
      age ??= 19;
      height ??= 180.0;
      weight ??= 55.0;
      bmi ??= weight / ((height / 100) * (height / 100)); // BMI = weight(kg) / height(m)^2
      hasDiabetes = map['hasDiabetes'] ?? false;
    }

    return PatientModel(
      patientId: id,
      firstName: firstName,
      lastName: lastName,
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      gender: map['gender'] ?? 'Not specified',
      age: age,
      height: height,
      weight: weight,
      bmi: bmi,
      hasDiabetes: hasDiabetes,
      assignedDoctorId: map['assignedDoctorId'] ?? '',
      medicalRecordName: map['medicalRecordName'] ?? '',
      surgeryType: map['surgeryType'] ?? '',
      emergencyContactName: map['emergencyContactName'] ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] ?? '',
      latestRiskScore: (map['latestRiskScore'] as num?)?.toDouble(),
      riskLevel: map['riskLevel'] ?? 'low',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'gender': gender,
      'age': age,
      'height': height,
      'weight': weight,
      'bmi': bmi,
      'hasDiabetes': hasDiabetes,
      'assignedDoctorId': assignedDoctorId,
      'medicalRecordName': medicalRecordName,
      'surgeryType': surgeryType,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'latestRiskScore': latestRiskScore,
      'riskLevel': riskLevel,
    };
  }
}

class DoctorModel {
  final String doctorId;
  final String fullName;
  final String specialization;
  final String email;
  final String licenseNumber;
  final String hospitalAffiliation;
  final List<String> patientIds;
  final bool isVerified;

  DoctorModel({
    required this.doctorId,
    required this.fullName,
    required this.specialization,
    required this.email,
    this.licenseNumber = '',
    this.hospitalAffiliation = '',
    this.patientIds = const [],
    this.isVerified = false,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorModel(
      doctorId: id,
      fullName: map['fullName'] ?? '',
      specialization: map['specialization'] ?? '',
      email: map['email'] ?? '',
      licenseNumber: map['licenseNumber'] ?? '',
      hospitalAffiliation: map['hospitalAffiliation'] ?? '',
      patientIds: List<String>.from(map['patientIds'] ?? []),
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'specialization': specialization,
      'email': email,
      'licenseNumber': licenseNumber,
      'hospitalAffiliation': hospitalAffiliation,
      'patientIds': patientIds,
      'isVerified': isVerified,
    };
  }
}

class DailyCheckIn {
  final String checkinId;
  final String patientId;
  final DateTime submittedAt;
  final bool vomiting;
  final int painLevel;
  final String mobilityStatus;
  final bool swelling;
  final bool discharge;
  final int sleepHours;
  final bool feverChills;
  final bool takingMedication;
  final String appetiteLevel;
  final List<String> infectionSigns;
  final String patientQueries;
  final double riskScore;
  final String riskLevel;
  final bool reviewedByDoctor;
  final WoundAnalysis? woundAnalysis;
  final GaitAnalysis? gaitAnalysis;
  final VoiceAnalysis? voiceAnalysis;
  final String? woundImageUrl;
  final String? gaitVideoUrl;
  final String? voiceNoteUrl;

  DailyCheckIn({
    required this.checkinId,
    required this.patientId,
    required this.submittedAt,
    this.vomiting = false,
    this.painLevel = 0,
    this.mobilityStatus = 'Yes',
    this.swelling = false,
    this.discharge = false,
    this.sleepHours = 8,
    this.feverChills = false,
    this.takingMedication = true,
    this.appetiteLevel = 'Good',
    this.infectionSigns = const [],
    this.patientQueries = '',
    this.riskScore = 0,
    this.riskLevel = 'low',
    this.reviewedByDoctor = false,
    this.woundAnalysis,
    this.gaitAnalysis,
    this.voiceAnalysis,
    this.woundImageUrl,
    this.gaitVideoUrl,
    this.voiceNoteUrl,
  });

  factory DailyCheckIn.fromMap(Map<String, dynamic> map, String id) {
    return DailyCheckIn(
      checkinId: id,
      patientId: map['patientId'] ?? '',
      submittedAt: (map['submittedAt'] as dynamic)?.toDate() ?? DateTime.now(),
      vomiting: map['vomiting'] ?? false,
      painLevel: map['painLevel'] ?? 0,
      mobilityStatus: map['mobilityStatus'] ?? 'Yes',
      swelling: map['swelling'] ?? false,
      discharge: map['discharge'] ?? false,
      sleepHours: map['sleepHours'] ?? 8,
      feverChills: map['feverChills'] ?? false,
      takingMedication: map['takingMedication'] ?? true,
      appetiteLevel: map['appetiteLevel'] ?? 'Good',
      infectionSigns: List<String>.from(map['infectionSigns'] ?? []),
      patientQueries: map['patientQueries'] ?? '',
      riskScore: (map['riskScore'] as num?)?.toDouble() ?? 0,
      riskLevel: map['riskLevel'] ?? 'low',
      reviewedByDoctor: map['reviewedByDoctor'] ?? false,
      woundAnalysis: map['woundAnalysis'] != null ? WoundAnalysis.fromMap(map['woundAnalysis']) : null,
      gaitAnalysis: map['gaitAnalysis'] != null ? GaitAnalysis.fromMap(map['gaitAnalysis']) : null,
      voiceAnalysis: map['voiceAnalysis'] != null ? VoiceAnalysis.fromMap(map['voiceAnalysis']) : null,
      woundImageUrl: map['woundImageUrl'],
      gaitVideoUrl: map['gaitVideoUrl'],
      voiceNoteUrl: map['voiceNoteUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'submittedAt': submittedAt,
      'vomiting': vomiting,
      'painLevel': painLevel,
      'mobilityStatus': mobilityStatus,
      'swelling': swelling,
      'discharge': discharge,
      'sleepHours': sleepHours,
      'feverChills': feverChills,
      'takingMedication': takingMedication,
      'appetiteLevel': appetiteLevel,
      'infectionSigns': infectionSigns,
      'patientQueries': patientQueries,
      'riskScore': riskScore,
      'riskLevel': riskLevel,
      'reviewedByDoctor': reviewedByDoctor,
      if (woundAnalysis != null) 'woundAnalysis': woundAnalysis!.toMap(),
      if (gaitAnalysis != null) 'gaitAnalysis': gaitAnalysis!.toMap(),
      if (voiceAnalysis != null) 'voiceAnalysis': voiceAnalysis!.toMap(),
      'woundImageUrl': woundImageUrl,
      'gaitVideoUrl': gaitVideoUrl,
      'voiceNoteUrl': voiceNoteUrl,
    };
  }
}

class WoundAnalysis {
  final double depth; // cm
  final double redness; // percentage 0-100
  final double granulation; // percentage 0-100
  final double healingScore; // 1-10
  final double visualRiskIndex; // 0-100

  WoundAnalysis({
    required this.depth,
    required this.redness,
    required this.granulation,
    required this.healingScore,
    required this.visualRiskIndex,
  });

  factory WoundAnalysis.fromMap(Map<String, dynamic> map) {
    return WoundAnalysis(
      depth: (map['depth'] as num?)?.toDouble() ?? 0.0,
      redness: (map['redness'] as num?)?.toDouble() ?? 0.0,
      granulation: (map['granulation'] as num?)?.toDouble() ?? 0.0,
      healingScore: (map['healingScore'] as num?)?.toDouble() ?? 0.0,
      visualRiskIndex: (map['visualRiskIndex'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'depth': depth,
      'redness': redness,
      'granulation': granulation,
      'healingScore': healingScore,
      'visualRiskIndex': visualRiskIndex,
    };
  }
}

class GaitAnalysis {
  final double strideLength;
  final double stepTime;
  final double cadence;

  GaitAnalysis({
    required this.strideLength,
    required this.stepTime,
    required this.cadence,
  });

  factory GaitAnalysis.fromMap(Map<String, dynamic> map) {
    return GaitAnalysis(
      strideLength: (map['strideLength'] as num?)?.toDouble() ?? 0.0,
      stepTime: (map['stepTime'] as num?)?.toDouble() ?? 0.0,
      cadence: (map['cadence'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'strideLength': strideLength,
      'stepTime': stepTime,
      'cadence': cadence,
    };
  }
}

class VoiceAnalysis {
  final int painLevel; // 1-10
  final double stressIndex; // 0-100
  final String mfccFeatures; // Label like "High Frequency Peaks"
  final double vocalJitter; // percentage
  final double audioRiskIndex; // 0-100

  VoiceAnalysis({
    required this.painLevel,
    required this.stressIndex,
    required this.mfccFeatures,
    required this.vocalJitter,
    required this.audioRiskIndex,
  });

  factory VoiceAnalysis.fromMap(Map<String, dynamic> map) {
    return VoiceAnalysis(
      painLevel: map['painLevel'] ?? 0,
      stressIndex: (map['stressIndex'] as num?)?.toDouble() ?? 0.0,
      mfccFeatures: map['mfccFeatures'] ?? 'Normal baseline',
      vocalJitter: (map['vocalJitter'] as num?)?.toDouble() ?? 0.0,
      audioRiskIndex: (map['audioRiskIndex'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'painLevel': painLevel,
      'stressIndex': stressIndex,
      'mfccFeatures': mfccFeatures,
      'vocalJitter': vocalJitter,
      'audioRiskIndex': audioRiskIndex,
    };
  }
}

class ChatMessage {
  final String messageId;
  final String senderId;
  final String senderType; // 'patient' or 'doctor'
  final String receiverId;
  final String messageText;
  final DateTime timestamp;
  final bool isRead;
  final String? mediaUrl; // Added for image/video attachments
  // Proof system additions
  final bool isProof;
  final String? taskId;
  final String? approvalStatus; // 'approved', 'rejected', or null

  ChatMessage({
    required this.messageId,
    required this.senderId,
    required this.senderType,
    required this.receiverId,
    required this.messageText,
    required this.timestamp,
    this.isRead = false,
    this.mediaUrl,
    this.isProof = false,
    this.taskId,
    this.approvalStatus,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, String id) {
    return ChatMessage(
      messageId: id,
      senderId: map['senderId'] ?? '',
      senderType: map['senderType'] ?? 'patient',
      receiverId: map['receiverId'] ?? '',
      messageText: map['messageText'] ?? '',
      timestamp: (map['timestamp'] as dynamic)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
      mediaUrl: map['mediaUrl'],
      isProof: map['isProof'] ?? false,
      taskId: map['taskId'],
      approvalStatus: map['approvalStatus'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderType': senderType,
      'receiverId': receiverId,
      'messageText': messageText,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': isRead,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      'isProof': isProof,
      if (taskId != null) 'taskId': taskId,
      if (approvalStatus != null) 'approvalStatus': approvalStatus,
    };
  }
}

class AppointmentModel {
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String status; // 'scheduled', 'completed', 'cancelled'
  final String notes;

  AppointmentModel({
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    this.patientName = '',
    this.doctorName = '',
    required this.appointmentDate,
    required this.appointmentTime,
    this.status = 'scheduled',
    this.notes = '',
  });

  factory AppointmentModel.fromMap(Map<String, dynamic> map, String id) {
    return AppointmentModel(
      appointmentId: id,
      patientId: map['patientId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorName: map['doctorName'] ?? '',
      appointmentDate: (map['appointmentDate'] as dynamic)?.toDate() ?? DateTime.now(),
      appointmentTime: map['appointmentTime'] ?? '',
      status: map['status'] ?? 'scheduled',
      notes: map['notes'] ?? '',
    );
  }
}

class DailyTask {
  final String taskId;
  final String patientId;
  final String doctorId;
  final String title;
  final String type; // 'medication' or 'dressing'
  final String status; // 'pending', 'proof_sent', 'approved', 'rejected'
  final DateTime createdAt;
  final DateTime? completedAt;

  DailyTask({
    required this.taskId,
    required this.patientId,
    required this.doctorId,
    required this.title,
    required this.type,
    this.status = 'pending',
    required this.createdAt,
    this.completedAt,
  });

  factory DailyTask.fromMap(Map<String, dynamic> map, String id) {
    return DailyTask(
      taskId: id,
      patientId: map['patientId'] ?? '',
      doctorId: map['doctorId'] ?? '',
      title: map['title'] ?? '',
      type: map['type'] ?? 'medication',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      completedAt: (map['completedAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'title': title,
      'type': type,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      if (completedAt != null) 'completedAt': completedAt,
    };
  }
}
