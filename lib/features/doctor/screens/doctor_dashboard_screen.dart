import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../core/services/mock_data_service.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/services/auth_service.dart';
import '../screens/patient_detail_screen.dart';
import '../../patient/screens/doctor_chat_screen.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  int _currentTab = 0;
  String _filterRisk = 'All';
  DoctorModel? _doctor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      setState(() {
        _doctor = authService.currentDoctor;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: IndexedStack(
                  index: _currentTab,
                  children: [
                    _buildPatientsTab(),
                    _buildMessagesTab(),
                    _buildScheduleTab(),
                    _buildProfileTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgDark.withOpacity(0.8),
        border: const Border(bottom: BorderSide(color: AppTheme.borderColor, width: 0.5)),
      ),
      child: Row(
        children: [
          _doctor != null ? Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(child: Text(_doctor!.fullName.substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
          ) : const CircleAvatar(backgroundColor: AppTheme.bgCard, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _doctor?.fullName ?? 'Loading...',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                if (_doctor != null) Text(
                  '${_doctor!.specialization} • ${_doctor!.hospitalAffiliation?.split(',')[0]}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          // Notification icon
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
                  Text('Doctor Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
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
                    title: 'Critical Patient Alert',
                    message: 'Patient S Akash reported High Pain (8/10). Automatic wound analysis elevated risk score.',
                    time: '10 min ago',
                    icon: Icons.personal_injury_outlined,
                    color: AppTheme.dangerColor,
                  ),
                  _notificationItem(
                    title: 'New Message',
                    message: 'S Akash: "My cast feels a bit tight around the ankle..."',
                    time: '15 min ago',
                    icon: Icons.message_outlined,
                    color: AppTheme.primaryColor,
                  ),
                  _notificationItem(
                    title: 'Appointment Changed',
                    message: 'Rahul V rescheduled their check-up to tomorrow 10:00 AM.',
                    time: '1 hour ago',
                    icon: Icons.edit_calendar_outlined,
                    color: AppTheme.warningColor,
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
        boxShadow: color == AppTheme.dangerColor ? [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, spreadRadius: 1)
        ] : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    Text(time, style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsTab() {
    if (_doctor == null) return const Center(child: CircularProgressIndicator());

    return StreamBuilder<List<PatientModel>>(
      stream: Provider.of<AuthService>(context, listen: false).getAssignedPatients(_doctor!.doctorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final patients = snapshot.data ?? [];
        final filteredPatients = _filterRisk == 'All' 
            ? patients 
            : patients.where((p) => p.riskLevel == _filterRisk.toLowerCase()).toList();

        return Column(
          children: [
            // Stats overview
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _statBadge('Total', patients.length.toString(), AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  _statBadge('High', patients.where((p) => p.riskLevel == 'high').length.toString(), AppTheme.dangerColor),
                  const SizedBox(width: 8),
                  _statBadge('Moderate', patients.where((p) => p.riskLevel == 'moderate').length.toString(), AppTheme.warningColor),
                  const SizedBox(width: 8),
                  _statBadge('Low', patients.where((p) => p.riskLevel == 'low').length.toString(), AppTheme.accentColor),
                ],
              ),
            ).animate().fadeIn(duration: 500.ms),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16, bottom: 12),
              child: Row(
                children: ['All', 'High', 'Moderate', 'Low'].map((filter) {
                  final isSelected = _filterRisk == filter;
                  Color filterColor = AppTheme.primaryColor;
                  if (filter == 'High') filterColor = AppTheme.dangerColor;
                  if (filter == 'Moderate') filterColor = AppTheme.warningColor;
                  if (filter == 'Low') filterColor = AppTheme.accentColor;

                  return GestureDetector(
                    onTap: () => setState(() => _filterRisk = filter),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? filterColor.withOpacity(0.2) : AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? filterColor : AppTheme.borderColor),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected ? filterColor : AppTheme.textSecondary,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ).animate().fadeIn(delay: 200.ms),

            // Patient list
            Expanded(
              child: filteredPatients.isEmpty 
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_off_outlined, size: 64, color: AppTheme.textMuted.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text('No patients found', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredPatients.length,
                    itemBuilder: (ctx, i) => _buildPatientCard(filteredPatients[i], i),
                  ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildPatientCard(PatientModel patient, int index) {
    Color riskColor = AppTheme.accentColor;
    LinearGradient riskGradient = AppTheme.successGradient;
    IconData riskIcon = Icons.check_circle_outline_rounded;
    if (patient.riskLevel == 'high') {
      riskColor = AppTheme.dangerColor;
      riskGradient = AppTheme.dangerGradient;
      riskIcon = Icons.warning_amber_rounded;
    } else if (patient.riskLevel == 'moderate') {
      riskColor = AppTheme.warningColor;
      riskGradient = AppTheme.warningGradient;
      riskIcon = Icons.info_outline_rounded;
    }

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => PatientDetailScreen(patient: patient),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: patient.riskLevel == 'high'
              ? [BoxShadow(color: AppTheme.dangerColor.withOpacity(0.1), blurRadius: 8)]
              : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar with risk indicator
                Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: riskGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          patient.firstName[0] + patient.lastName[0],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: riskColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.bgCard, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${patient.firstName} ${patient.lastName}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      Text(
                        patient.surgeryType ?? 'Surgery',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                      Text(
                        patient.medicalRecordName ?? '',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),

                // Risk score
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: riskGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${patient.latestRiskScore?.toStringAsFixed(0) ?? '--'}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patient.riskLevel?.toUpperCase() ?? 'N/A',
                      style: TextStyle(fontSize: 11, color: riskColor, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),

                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
              ],
            ),

            if (patient.riskLevel == 'high') ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.dangerColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.dangerColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppTheme.dangerColor, size: 14),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'High risk patient — Immediate attention required',
                        style: TextStyle(fontSize: 12, color: AppTheme.dangerColor, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 100 * index), duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildMessagesTab() {
    if (_doctor == null) return const Center(child: CircularProgressIndicator());

    return StreamBuilder<List<PatientModel>>(
      stream: Provider.of<AuthService>(context, listen: false).getAssignedPatients(_doctor!.doctorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final patients = snapshot.data ?? [];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: const TextField(
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search patients to chat...',
                    hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    icon: Icon(Icons.search_rounded, color: AppTheme.textMuted, size: 20),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 400.ms),

            Expanded(
              child: patients.isEmpty 
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text('No patients to chat with', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: patients.length,
                    itemBuilder: (ctx, i) {
                      final patient = patients[i];
                      return GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              backgroundColor: AppTheme.bgDark,
                              title: Text('${patient.firstName} ${patient.lastName}'),
                              leading: IconButton(
                                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            body: Container(
                              decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
                              child: SafeArea(
                                child: DoctorChatScreen(
                                  patientId: patient.patientId,
                                  doctorId: _doctor!.doctorId,
                                ),
                              ),
                            ),
                          ),
                        )),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: const BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    patient.firstName[0] + patient.lastName[0],
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${patient.firstName} ${patient.lastName}',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Tap to open chat',
                                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: AppTheme.accentColor, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(delay: Duration(milliseconds: 50 * i), duration: 400.ms).slideX(begin: 0.05);
                    },
                  ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildScheduleTab() {
    final appointments = MockDataService.getMockAppointments('doc001', true);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                DateFormat('EEEE, MMM dd, yyyy').format(DateTime.now()),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
            ],
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 20),
          const Text('Upcoming Appointments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 12),

          ...appointments.asMap().entries.map((e) {
            final apt = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(apt.patientName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        Text(
                          '${DateFormat('MMM dd').format(apt.appointmentDate)} • ${apt.appointmentTime}',
                          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        Text(apt.notes ?? '', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
                    ),
                    child: Text(apt.status.toUpperCase(), style: TextStyle(fontSize: 11, color: AppTheme.accentColor, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 200 + e.key * 100), duration: 500.ms).slideY(begin: 0.1);
          }),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text(_doctor?.fullName.substring(0, 2).toUpperCase() ?? '??', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 32))),
                ).animate().scale(begin: const Offset(0.8, 0.8), curve: Curves.elasticOut),

                const SizedBox(height: 14),
                Text(_doctor?.fullName ?? 'Loading...', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)).animate().fadeIn(delay: 200.ms),
                if (_doctor != null) Text(_doctor!.specialization, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)).animate().fadeIn(delay: 300.ms),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (_doctor != null) ...[
            _infoSection('Professional', Icons.work_outline_rounded, [
              _infoRow('License', _doctor!.licenseNumber ?? 'N/A'),
              _infoRow('Hospital', _doctor!.hospitalAffiliation ?? 'N/A'),
              _infoRow('Specialization', _doctor!.specialization),
            ]),

            const SizedBox(height: 16),

            _infoSection('Work Experience', Icons.history_edu_outlined, [
              _infoRow('2018 - Present', 'Senior Orthopedic Surgeon\n${_doctor!.hospitalAffiliation ?? "Hospital"}'),
              _infoRow('2014 - 2018', 'Resident Surgeon\nApollo Hospitals, Bangalore'),
              _infoRow('2010 - 2014', 'Medical Officer\nAIIMS, New Delhi'),
            ]),

            const SizedBox(height: 16),

            _infoSection('Account', Icons.manage_accounts_outlined, [
              _infoRow('Email', _doctor!.email),
              _infoRow('Doctor ID', _doctor!.doctorId),
              _infoRow('Status', 'Verified ✓'),
            ]),
          ],

          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () {
              Provider.of<AuthService>(context, listen: false).logout();
              Navigator.pushNamedAndRemoveUntil(context, AppRouter.login, (route) => false);
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
              side: BorderSide(color: AppTheme.dangerColor.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _infoSection(String title, IconData icon, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppTheme.borderColor),
          const SizedBox(height: 8),
          ...rows,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _statBadge(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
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
          BottomNavigationBarItem(icon: Icon(Icons.group_outlined), activeIcon: Icon(Icons.group_rounded), label: 'Patients'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), activeIcon: Icon(Icons.chat_bubble_rounded), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.date_range_outlined), activeIcon: Icon(Icons.date_range_rounded), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
