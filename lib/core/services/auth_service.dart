import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/models.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  bool _isGoogleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (!_isGoogleInitialized) {
      await GoogleSignIn.instance.initialize();
      _isGoogleInitialized = true;
    }
  }

  String? _currentUserId;
  String? _currentUserRole;
  PatientModel? _currentPatient;
  DoctorModel? _currentDoctor;
  bool _isLoading = false;

  String? get currentUserId => _currentUserId;
  String? get currentUserRole => _currentUserRole;
  PatientModel? get currentPatient => _currentPatient;
  DoctorModel? get currentDoctor => _currentDoctor;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _auth.currentUser != null;

  Future<void> checkAuthState() async {
    final user = _auth.currentUser;
    if (user != null) {
      _currentUserId = user.uid;
      final prefs = await SharedPreferences.getInstance();
      _currentUserRole = prefs.getString('userRole');

      if (_currentUserRole == 'patient') {
        await _fetchPatientData(user.uid);
      } else if (_currentUserRole == 'doctor') {
        await _fetchDoctorData(user.uid);
      }
    }
    notifyListeners();
  }

  Future<void> _fetchPatientData(String uid) async {
    try {
      final doc = await _firestore.collection('patients').doc(uid).get();
      if (doc.exists) {
        _currentPatient = PatientModel.fromMap(doc.data()!, uid);

        // Auto-assign to Dr. Koushik P if not already assigned
        if (_currentPatient!.assignedDoctorId.isEmpty) {
          String? doctorId;

          // Try exact name first
          final exactQuery = await _firestore
              .collection('doctors')
              .where('fullName', isEqualTo: 'Dr. Koushik P')
              .limit(1)
              .get();

          if (exactQuery.docs.isNotEmpty) {
            doctorId = exactQuery.docs.first.id;
          } else {
            // Fallback: take the first doctor in the collection
            final allDoctors = await _firestore.collection('doctors').limit(1).get();
            if (allDoctors.docs.isNotEmpty) {
              doctorId = allDoctors.docs.first.id;
              debugPrint('Auto-assign fallback: using first available doctor ${allDoctors.docs.first.data()['fullName']}');
            }
          }

          if (doctorId != null) {
            await _firestore.collection('patients').doc(uid).update({
              'assignedDoctorId': doctorId,
            });
            // Reload patient with updated doctor ID
            final updated = await _firestore.collection('patients').doc(uid).get();
            _currentPatient = PatientModel.fromMap(updated.data()!, uid);
            debugPrint('Auto-assigned patient $uid to doctor $doctorId');
          } else {
            debugPrint('No doctors found in Firestore - skipping auto-assign');
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching patient data: $e');
    }
  }

  Future<void> _fetchDoctorData(String uid) async {
    try {
      final doc = await _firestore.collection('doctors').doc(uid).get();
      if (doc.exists) {
        _currentDoctor = DoctorModel.fromMap(doc.data()!, uid);
        
        // Auto-assign S Akash if currently unassigned (for testing edge cases)
        try {
          final unassignedQuery = await _firestore
              .collection('patients')
              .get();
              
          for (var patientDoc in unassignedQuery.docs) {
            final patientData = patientDoc.data();
            final currentAssignment = patientData['assignedDoctorId'];
            
            // Re-assign Akash if he has the wrong mock ID ("123", "doc001", or empty)
            if (currentAssignment == '' || currentAssignment == '123' || currentAssignment == 'doc001') {
              if (patientData['firstName'] == 'S' && patientData['lastName'] == 'Akash' ||
                  patientData['firstName'] == 'S Akash') {
                await _firestore.collection('patients').doc(patientDoc.id).update({
                  'assignedDoctorId': uid,
                });
                debugPrint('Auto-assigned S Akash to doctor $uid');
                
                await seedMockTasks(uid, patientDoc.id);
              }
            } else if (currentAssignment == uid) {
               // Already assigned, still seed tasks just in case they don't exist
               if (patientData['firstName'] == 'S' && patientData['lastName'] == 'Akash' ||
                  patientData['firstName'] == 'S Akash') {
                  await seedMockTasks(uid, patientDoc.id);
               }
            }
          }
        } catch (e) {
          debugPrint('Silent error checking for unassigned S Akash: $e');
        }
      }
    } catch (e) {
      debugPrint('Error fetching doctor data: $e');
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _ensureGoogleInitialized();
      
      // Force account selection dialog by signing out first
      await GoogleSignIn.instance.signOut();
      
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
      
      // Get authentication tokens
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      
      // Get access token for Firebase via authorizationClient
      final authz = await googleUser.authorizationClient.authorizeScopes([]);
      final String accessToken = authz.accessToken;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        _currentUserId = user.uid;
        // Default Google Sign-In to patient role for this demo
        _currentUserRole = 'patient';
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.uid);
        await prefs.setString('userRole', 'patient');
        
        // Initial check if patient data exists
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (!userDoc.exists) {
          // New user from Google Sign In
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': user.email,
            'role': 'patient',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        
        await _fetchPatientData(user.uid);
      }

      _isLoading = false;
      notifyListeners();
      return {'success': true, 'role': 'patient'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'Google Sign-In failed: $e'};
    }
  }

  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;
      
      // Verify if the user has the correct role for this login attempt
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists || userDoc.data()?['role'] != role) {
        await _auth.signOut();
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'error': 'Incorrect role for this account'};
      }

      _currentUserId = uid;
      _currentUserRole = role;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userId', uid);
      await prefs.setString('userRole', role);

      if (role == 'patient') {
        await _fetchPatientData(uid);
      } else {
        await _fetchDoctorData(uid);
      }

      _isLoading = false;
      notifyListeners();
      return {'success': true, 'role': role};
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.message ?? 'Authentication failed'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'An unexpected error occurred'};
    }
  }

  Future<Map<String, dynamic>> registerPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String doctorId,
    required String medicalRecordName,
    required String surgeryType,
    required String emergencyContactName,
    required String emergencyContactPhone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      final patient = PatientModel(
        patientId: uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phone,
        gender: gender,
        assignedDoctorId: doctorId,
        medicalRecordName: medicalRecordName,
        surgeryType: surgeryType,
        emergencyContactName: emergencyContactName,
        emergencyContactPhone: emergencyContactPhone,
        latestRiskScore: 0.0,
        riskLevel: 'low',
      );

      // Save user role and clinical data in separate collections
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'role': 'patient',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('patients').doc(uid).set(patient.toMap());

      _isLoading = false;
      notifyListeners();
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.message ?? 'Registration failed'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'An unexpected error occurred'};
    }
  }

  Future<Map<String, dynamic>> registerDoctor({
    required String fullName,
    required String email,
    required String password,
    required String specialization,
    required String licenseNumber,
    required String hospitalAffiliation,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      final doctor = DoctorModel(
        doctorId: uid,
        fullName: fullName,
        email: email,
        specialization: specialization,
        licenseNumber: licenseNumber,
        hospitalAffiliation: hospitalAffiliation,
        isVerified: false, // Wait for admin verification
        patientIds: [],
      );

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'role': 'doctor',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('doctors').doc(uid).set(doctor.toMap());

      _isLoading = false;
      notifyListeners();
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.message ?? 'Registration failed'};
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': 'An unexpected error occurred'};
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _currentUserId = null;
    _currentUserRole = null;
    _currentPatient = null;
    _currentDoctor = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> submitDailyCheckIn(DailyCheckIn checkIn) async {
    _isLoading = true;
    notifyListeners();

    try {
      debugPrint('Attempting to add check-in to Firestore for patient: ${checkIn.patientId}');
      final docRef = await _firestore.collection('checkins').add(checkIn.toMap());
      debugPrint('Check-in added successfully with ID: ${docRef.id}');
      
      debugPrint('Attempting to update patient document: ${checkIn.patientId}');
      await _firestore.collection('patients').doc(checkIn.patientId).update({
        'latestRiskScore': checkIn.riskScore,
        'riskLevel': checkIn.riskLevel,
      });
      debugPrint('Patient document updated successfully');

      // Refresh the cached patient model so Consumer<AuthService> rebuilds
      await _fetchPatientData(checkIn.patientId);

      _isLoading = false;
      notifyListeners();
      return {'success': true, 'id': docRef.id};
    } catch (e) {
      debugPrint('Error in submitDailyCheckIn: $e');
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<DailyCheckIn?> getLatestCheckIn(String patientId) async {
    try {
      final snapshot = await _firestore
          .collection('checkins')
          .where('patientId', isEqualTo: patientId)
          .orderBy('submittedAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return DailyCheckIn.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting latest check-in: $e');
      return null;
    }
  }

  // Real-time Streams
  Stream<List<PatientModel>> getAssignedPatients(String doctorId) {
    debugPrint('Initializing patient stream for Doc UID: $doctorId');
    return _firestore
        .collection('patients')
        .snapshots()
        .map((snapshot) {
          debugPrint('Firestore snapshot pushed ${snapshot.docs.length} patient records.');
          final assigned = snapshot.docs
              .map((doc) => PatientModel.fromMap(doc.data(), doc.id))
              .where((p) {
                final match = p.assignedDoctorId == doctorId || 
                              p.assignedDoctorId == 'doc001' ||
                              p.assignedDoctorId == '123' ||
                              p.assignedDoctorId == '';
                
                debugPrint('Evaluating Patient: ${p.firstName}, ID: ${p.patientId}, assignedDoc: "${p.assignedDoctorId}" -> match: $match');
                
                return match;
              })
              .toList();
          debugPrint('Final filtered count passed to UI: ${assigned.length}');
          return assigned;
        });
  }

  /// Real-time stream of the current patient's Firestore document.
  /// Use this to get live risk score updates after check-in.
  Stream<PatientModel?> getPatientStream(String patientId) {
    return _firestore
        .collection('patients')
        .doc(patientId)
        .snapshots()
        .map((doc) => doc.exists ? PatientModel.fromMap(doc.data()!, doc.id) : null);
  }

  Stream<List<DailyCheckIn>> getPatientCheckins(String patientId) {
    return _firestore
        .collection('checkins')
        .where('patientId', isEqualTo: patientId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyCheckIn.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ChatMessage>> getChatMessages(String userId1, String userId2) {
    // We use userId1 (which is typically the patientId) to fetch all messages
    // for this patient. This avoids issues where the patient's assignedDoctorId
    // was a mock ID like 'doc001' but the doctor logged in with a real UID.
    return _firestore
        .collection('messages')
        .where('participants', arrayContains: userId1)
        .snapshots()
        .map((snapshot) {
          final messages = snapshot.docs
              .map((doc) => ChatMessage.fromMap(doc.data(), doc.id))
              .toList();
          // Sort newest first in memory
          messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return messages;
        });
  }

  Future<void> sendMessage(ChatMessage message) async {
    try {
      await _firestore.collection('messages').add({
        ...message.toMap(),
        'participants': [message.senderId, message.receiverId],
      });
      debugPrint('Message sent from ${message.senderId} to ${message.receiverId}');
    } catch (e) {
      debugPrint('ERROR sending message: $e');
      rethrow;
    }
  }

  /// Assign a patient to a doctor in Firestore.
  Future<Map<String, dynamic>> assignPatientToDoctor(String patientId, String doctorId) async {
    try {
      await _firestore.collection('patients').doc(patientId).update({
        'assignedDoctorId': doctorId,
      });
      // Refresh local patient data if this is the current patient
      if (_currentPatient != null && _currentPatient!.patientId == patientId) {
        await _fetchPatientData(patientId);
        notifyListeners();
      }
      return {'success': true};
    } catch (e) {
      debugPrint('Error assigning patient: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // --- Daily Tasks (Medication & Dressing) ---
  
  Stream<List<DailyTask>> getPatientTasks(String patientId) {
    return _firestore
        .collection('tasks')
        .where('patientId', isEqualTo: patientId)
        .snapshots()
        .map((snapshot) {
           final tasks = snapshot.docs.map((doc) => DailyTask.fromMap(doc.data(), doc.id)).toList();
           tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Newest first
           return tasks;
        });
  }

  Future<void> addDailyTask(DailyTask task) async {
    try {
      await _firestore.collection('tasks').add(task.toMap());
    } catch (e) {
      debugPrint('Error adding task: $e');
    }
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    try {
      Map<String, dynamic> updates = {'status': status};
      if (status == 'approved') {
        updates['completedAt'] = FieldValue.serverTimestamp();
      }
      await _firestore.collection('tasks').doc(taskId).update(updates);
    } catch (e) {
      debugPrint('Error updating task status: $e');
    }
  }

  Future<void> updateMessageApproval(String messageId, String status) async {
    try {
      await _firestore.collection('messages').doc(messageId).update({
        'approvalStatus': status,
      });
    } catch (e) {
      debugPrint('Error updating message approval: $e');
    }
  }

  Future<void> seedMockTasks(String doctorId, String patientId) async {
    try {
      final snapshot = await _firestore.collection('tasks').where('patientId', isEqualTo: patientId).get();
      if (snapshot.docs.isEmpty) {
        await addDailyTask(DailyTask(
          taskId: '',
          patientId: patientId,
          doctorId: doctorId,
          title: 'Take Dolo 650mg (Paracetamol)',
          type: 'medication',
          createdAt: DateTime.now(),
        ));
        await addDailyTask(DailyTask(
          taskId: '',
          patientId: patientId,
          doctorId: doctorId,
          title: 'Apply Povidone-Iodine (Betadine) Dressing',
          type: 'dressing',
          createdAt: DateTime.now(),
        ));
        debugPrint('Seeded mock DailyTasks for patient $patientId');
      }
    } catch (e) {
      debugPrint('Error seeding mock tasks: $e');
    }
  }
}
