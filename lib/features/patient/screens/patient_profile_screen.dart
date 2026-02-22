import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/services/auth_service.dart';

class PatientProfileScreen extends StatelessWidget {
  final PatientModel patient;

  const PatientProfileScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text('My Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                // Avatar section
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.35), blurRadius: 20, spreadRadius: 2)],
                        ),
                        child: Center(
                          child: Text(
                            patient.firstName[0] + patient.lastName[0],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 36),
                          ),
                        ),
                      ).animate().scale(begin: const Offset(0.8, 0.8), curve: Curves.elasticOut),

                      const SizedBox(height: 16),

                      Text(
                        '${patient.firstName} ${patient.lastName}',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                      ).animate().fadeIn(delay: 200.ms),

                      Text(
                        patient.email,
                        style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                      ).animate().fadeIn(delay: 300.ms),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('🏥 Patient', style: TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
                      ).animate().fadeIn(delay: 400.ms),
                    ],
                  ),
                ),

                // Stats row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _statCard('Risk Score', '${patient.latestRiskScore?.toStringAsFixed(0) ?? '--'}', '/100', AppTheme.warningColor),
                      const SizedBox(width: 12),
                      _statCard('Recovery Day', '${DateTime.now().difference(DateTime(2025, 1, 15)).inDays}', 'days', AppTheme.accentColor),
                      const SizedBox(width: 12),
                      _statCard('Check-ins', '27', 'done', AppTheme.primaryColor),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 24),

                // Medical Info
                _infoSection(
                  context,
                  'Medical Details',
                  Icons.medical_information_outlined,
                  [
                    _infoRow('Surgery Type', patient.surgeryType),
                    _infoRow('Medical Record', patient.medicalRecordName),
                    _infoRow('Assigned Doctor', 'Dr. Kavya Reddy'),
                    _infoRow('Risk Level', patient.riskLevel?.toUpperCase() ?? 'N/A'),
                  ],
                  500,
                ),

                const SizedBox(height: 16),

                // Personal Info
                _infoSection(
                  context,
                  'Personal Information',
                  Icons.person_outline_rounded,
                  [
                    _infoRow('Full Name', '${patient.firstName} ${patient.lastName}'),
                    _infoRow('Gender', patient.gender.isNotEmpty ? patient.gender : 'N/A'),
                    _infoRow('Age', patient.age != null ? '${patient.age} yrs' : 'N/A'),
                    _infoRow('Phone', patient.phoneNumber.isNotEmpty ? patient.phoneNumber : 'N/A'),
                    _infoRow('Email', patient.email),
                  ],
                  600,
                ),

                const SizedBox(height: 16),

                // Health Metrics
                _infoSection(
                  context,
                  'Health Metrics',
                  Icons.monitor_weight_outlined,
                  [
                    _infoRow('Height', patient.height != null ? '${patient.height?.toStringAsFixed(1)} cm' : 'N/A'),
                    _infoRow('Weight', patient.weight != null ? '${patient.weight?.toStringAsFixed(1)} kg' : 'N/A'),
                    if (patient.bmi != null) _bmiRow(patient.bmi!),
                    _infoRow('Diabetes', patient.hasDiabetes ? 'Yes ⚠️' : 'No ✓'),
                  ],
                  650,
                ),

                const SizedBox(height: 16),

                // Emergency Contact
                _infoSection(
                  context,
                  'Emergency Contact',
                  Icons.emergency_outlined,
                  [
                    _infoRow('Name', patient.emergencyContactName ?? 'N/A'),
                    _infoRow('Phone', patient.emergencyContactPhone ?? 'N/A'),
                    _infoRow('Relation', 'Family'),
                  ],
                  700,
                ),

                const SizedBox(height: 24),

                // Logout button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OutlinedButton.icon(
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
                  ),
                ).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, String unit, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            Text(unit, style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _infoSection(BuildContext context, String title, IconData icon, List<Widget> rows, int delay) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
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
      ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 500.ms).slideY(begin: 0.1),
    );
  }

  Widget _bmiRow(double bmi) {
    Color bmiColor;
    String bmiLabel;

    if (bmi < 18.5) {
      bmiColor = AppTheme.warningColor; 
      bmiLabel = 'Underweight';
    } else if (bmi >= 18.5 && bmi <= 24.9) {
      bmiColor = AppTheme.successColor; 
      bmiLabel = 'Healthy';
    } else if (bmi >= 25.0 && bmi <= 29.9) {
      bmiColor = AppTheme.warningColor; 
      bmiLabel = 'Overweight';
    } else {
      bmiColor = AppTheme.dangerColor; 
      bmiLabel = 'Obese';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 110,
            child: Text('BMI', style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: bmiColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  '${bmi.toStringAsFixed(1)} ($bmiLabel)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: bmiColor),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
          ),
        ],
      ),
    );
  }
}
