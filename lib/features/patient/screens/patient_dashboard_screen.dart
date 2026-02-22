import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/models/models.dart';
import '../../../core/services/mock_data_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../shared/widgets/gradient_button.dart';
import 'patient_checkin_screen.dart';
import 'appointment_booking_screen.dart';
import 'patient_profile_screen.dart';
import 'emergency_screen.dart';
import 'doctor_chat_screen.dart';
import '../widgets/risk_gauge_widget.dart';
import '../widgets/ai_analysis_card.dart';
import '../widgets/risk_trend_chart.dart';

class PatientDashboardScreen extends StatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  State<PatientDashboardScreen> createState() => _PatientDashboardScreenState();
}

class _PatientDashboardScreenState extends State<PatientDashboardScreen> with TickerProviderStateMixin {
  int _currentTab = 0;
  late AnimationController _pulseController;
  PatientModel? _patient;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Get real patient data from AuthService
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      setState(() {
        _patient = authService.currentPatient;
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final initialPatient = authService.currentPatient ?? _patient;

    if (initialPatient == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: StreamBuilder<PatientModel?>(
            stream: authService.getPatientStream(initialPatient.patientId),
            builder: (context, patientSnapshot) {
              final patient = patientSnapshot.data ?? initialPatient;
              return Column(
                children: [
                  _buildAppBarWithPatient(patient),
                  Expanded(
                    child: StreamBuilder<List<DailyCheckIn>>(
                      stream: authService.getPatientCheckins(patient.patientId),
                      builder: (context, snapshot) {
                        final checkins = snapshot.data ?? [];
                        final latest = checkins.isNotEmpty ? checkins.first : null;
                        return IndexedStack(
                          index: _currentTab,
                          children: [
                            _buildHomeTab(latest, checkins, patient),
                            DoctorChatScreen(
                              patientId: patient.patientId,
                              doctorId: patient.assignedDoctorId.isNotEmpty
                                  ? patient.assignedDoctorId
                                  : 'doc001',
                            ),
                            const EmergencyScreen(),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildAppBarWithPatient(PatientModel patient) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgDark.withOpacity(0.8),
        border: const Border(bottom: BorderSide(color: AppTheme.borderColor, width: 0.5)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PatientProfileScreen(patient: patient))),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  patient.firstName[0] + patient.lastName[0],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${patient.firstName} 👋',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                Text(
                  'Dr. Koushik P • Recovery Monitoring',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          // Risk level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: patient.riskLevel == 'high' ? AppTheme.dangerGradient : 
                       patient.riskLevel == 'moderate' ? AppTheme.warningGradient : 
                       AppTheme.successGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (ctx, _) => Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5 + _pulseController.value * 0.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(patient.riskLevel.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary, size: 24),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.dangerColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () => _showNotifications(context),
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppTheme.bgDark,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppTheme.textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Icon(Icons.notifications_active_rounded, color: AppTheme.primaryColor),
                  SizedBox(width: 10),
                  Text('Notifications & Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppTheme.borderColor),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _notificationItem(
                    title: 'New Analysis Report',
                    message: 'Your latest daily check-in has been analyzed. Risk level is Moderate.',
                    time: '10 min ago',
                    icon: Icons.analytics_outlined,
                    color: AppTheme.warningColor,
                  ),
                  _notificationItem(
                    title: 'Doctor Message',
                    message: 'Dr. Koushik P: "Please continue with the current medication dose."',
                    time: '2 hours ago',
                    icon: Icons.message_outlined,
                    color: AppTheme.primaryColor,
                  ),
                  _notificationItem(
                    title: 'Wound Dressing Reminder',
                    message: 'It is time to change your surgical dressing as prescribed.',
                    time: 'Yesterday',
                    icon: Icons.healing_outlined,
                    color: AppTheme.accentColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationItem({required String title, required String message, required String time, required IconData icon, required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    Text(time, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(DailyCheckIn? latest, List<DailyCheckIn> checkins, PatientModel patient) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // AI Risk Score Main Panel
          RiskGaugeWidget(
            riskScore: patient.latestRiskScore ?? 0,
            riskLevel: patient.riskLevel,
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),

          const SizedBox(height: 16),

          // 7-Day Trend (or actual history)
          RiskTrendChart(
            data: checkins.length >= 2 
                ? checkins.take(7).map((c) => c.riskScore).toList().reversed.toList()
                : [0, 0, 0, 0, 0, 0, patient.latestRiskScore ?? 0],
          ).animate().fadeIn(delay: 200.ms, duration: 600.ms),

          const SizedBox(height: 16),

          // Today's Prescriptions & Dressing Tasks
          _buildDailyTasksCard(patient).animate().fadeIn(delay: 250.ms, duration: 600.ms),

          const SizedBox(height: 16),

          // Multi-Modal AI Analysis Cards
          Text(
            'AI Analysis Results',
            style: Theme.of(context).textTheme.headlineSmall,
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 12),

          AiAnalysisCard(
            title: 'Wound Healing',
            icon: Icons.healing,
            iconGradient: AppTheme.dangerGradient,
            analysis: WoundAnalysis(
              depth: 0.8,
              redness: 45.0,
              granulation: 70.0,
              healingScore: 6.5,
              visualRiskIndex: latest?.riskScore ?? 0,
            ),
          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.1),

          const SizedBox(height: 12),

          AiAnalysisCard(
            title: 'Gait & Mobility',
            icon: Icons.directions_walk,
            iconGradient: AppTheme.primaryGradient,
            gaitAnalysis: GaitAnalysis(
              strideLength: 1.2,
              stepTime: 1.1,
              cadence: 105,
            ),
          ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),

          const SizedBox(height: 12),

          AiAnalysisCard(
            title: 'Voice Biomarkers',
            icon: Icons.graphic_eq,
            iconGradient: AppTheme.successGradient,
            voiceAnalysis: VoiceAnalysis(
              painLevel: latest?.painLevel ?? 0,
              stressIndex: 45.0,
              mfccFeatures: 'Normal baseline',
              vocalJitter: 1.2,
              audioRiskIndex: 20.0,
            ),
          ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.1),

          const SizedBox(height: 16),

          // Alert Panel
          _buildAlertPanel().animate().fadeIn(delay: 700.ms),

          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  text: 'Daily Check-In',
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PatientCheckinScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: 'Book Appointment',
                  icon: Icons.calendar_today_outlined,
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppointmentBookingScreen(patient: patient))),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B2FFF), Color(0xFF00D4FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 800.ms).scale(begin: const Offset(0.95, 0.95)),

          const SizedBox(height: 20),

          // Security Footer
          _buildSecurityFooter().animate().fadeIn(delay: 900.ms),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAlertPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.warningColor.withOpacity(0.12),
            AppTheme.warningColor.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.warningColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.warningGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('MODERATE ALERT', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const Spacer(),
              Text('2 hrs ago', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Slight elevation in pain stress index detected',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            'Your voice biomarker analysis shows mild stress indicators. This is within acceptable recovery range.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 10),
          const Divider(color: AppTheme.borderColor),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.recommend_outlined, color: AppTheme.primaryColor, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Suggested: Rest adequately, take prescribed painkillers',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.verified_user_outlined, color: AppTheme.accentColor, size: 14),
              const SizedBox(width: 6),
              Text(
                'This is an AI suggestion. Your doctor will review shortly.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityFooter() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _securityItem(Icons.lock_outline_rounded, 'Encrypted'),
          Container(width: 1, height: 24, color: AppTheme.borderColor),
          _securityItem(Icons.person_pin_circle_outlined, 'Human-in-Loop'),
          Container(width: 1, height: 24, color: AppTheme.borderColor),
          _securityItem(Icons.verified_outlined, 'HIPAA Ready'),
        ],
      ),
    );
  }

  Widget _securityItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.accentColor),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
      ],
    );
  }

  Widget _buildDailyTasksCard(PatientModel patient) {
    return StreamBuilder<List<DailyTask>>(
      stream: Provider.of<AuthService>(context, listen: false).getPatientTasks(patient.patientId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final tasks = snapshot.data ?? [];
        if (tasks.isEmpty) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor.withOpacity(0.15), AppTheme.primaryColor.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_turned_in_rounded, color: AppTheme.primaryColor, size: 24),
                  const SizedBox(width: 8),
                  const Text("Today's Treatment Plan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                ],
              ),
              const SizedBox(height: 12),
              ...tasks.map((t) => _buildPatientTaskItem(t, patient)),
            ],
          ),
        );
      }
    );
  }

  Widget _buildPatientTaskItem(DailyTask task, PatientModel patient) {
    IconData icon = task.type == 'medication' ? Icons.medication_liquid_rounded : Icons.healing_rounded;
    Color color = task.type == 'medication' ? AppTheme.primaryColor : AppTheme.warningColor;
    bool isPending = task.status == 'pending';
    bool isProofSent = task.status == 'proof_sent';
    bool isRejected = task.status == 'rejected';
    bool isCompleted = task.status == 'approved';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCompleted ? AppTheme.successColor.withOpacity(0.5) : AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(task.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              ),
              if (isCompleted)
                const Icon(Icons.check_circle_rounded, color: AppTheme.successColor, size: 20)
              else if (isProofSent)
                const Text('Under Review ⏳', style: TextStyle(fontSize: 12, color: AppTheme.warningColor, fontWeight: FontWeight.w600))
              else if (isRejected)
                const Text('Rejected ❌', style: TextStyle(fontSize: 12, color: AppTheme.dangerColor, fontWeight: FontWeight.w600)),
            ],
          ),
          if (isPending || isRejected) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _uploadProof(task, patient),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text('Upload Proof Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  foregroundColor: AppTheme.primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.5)),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _uploadProof(DailyTask task, PatientModel patient) async {
    final authService = Provider.of<AuthService>(context, listen: false);

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulating photo upload...')));
    await Future.delayed(const Duration(seconds: 1));

    // Determine mock image URL based on task type
    String mockUrl = task.type == 'medication' 
        ? 'https://images.unsplash.com/photo-1584308666744-24d5e4a8c909?auto=format&fit=crop&q=80&w=300' // pills
        : 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?auto=format&fit=crop&q=80&w=300'; // bandage/doctor

    final msg = ChatMessage(
      messageId: '',
      senderId: patient.patientId,
      senderType: 'patient',
      receiverId: patient.assignedDoctorId.isNotEmpty ? patient.assignedDoctorId : 'doc001',
      messageText: 'Proof submitted for: ${task.title}',
      timestamp: DateTime.now(),
      mediaUrl: mockUrl,
      isProof: true,
      taskId: task.taskId,
    );

    // Send the message and update task status
    await authService.sendMessage(msg);
    await authService.updateTaskStatus(task.taskId, 'proof_sent');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proof submitted successfully! Doctor will review.')));
    }
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.borderColor, width: 0.5)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        backgroundColor: Colors.transparent,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textMuted,
        elevation: 0,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Doctor Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emergency_rounded),
            activeIcon: Icon(Icons.emergency_rounded),
            label: 'Emergency',
          ),
        ],
      ),
    );
  }
}
