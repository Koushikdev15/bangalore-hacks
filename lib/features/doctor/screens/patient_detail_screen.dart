import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/mock_data_service.dart';
import '../../patient/widgets/risk_trend_chart.dart';
import '../../patient/screens/doctor_chat_screen.dart';
import '../../../core/services/pdf_service.dart';

class PatientDetailScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DailyCheckIn? _latestCheckIn;
  bool _isLoadingCheckIn = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color get _riskColor {
    if (widget.patient.riskLevel == 'high') return AppTheme.dangerColor;
    if (widget.patient.riskLevel == 'moderate') return AppTheme.warningColor;
    return AppTheme.accentColor;
  }

  LinearGradient get _riskGradient {
    if (widget.patient.riskLevel == 'high') return AppTheme.dangerGradient;
    if (widget.patient.riskLevel == 'moderate') return AppTheme.warningGradient;
    return AppTheme.successGradient;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: StreamBuilder<PatientModel?>(
            stream: Provider.of<AuthService>(context, listen: false)
                .getPatientStream(widget.patient.patientId),
            builder: (context, patientSnap) {
              final patient = patientSnap.data ?? widget.patient;
              final riskColor = patient.riskLevel == 'high'
                  ? AppTheme.dangerColor
                  : patient.riskLevel == 'moderate'
                      ? AppTheme.warningColor
                      : AppTheme.accentColor;
              final riskGradient = patient.riskLevel == 'high'
                  ? AppTheme.dangerGradient
                  : patient.riskLevel == 'moderate'
                      ? AppTheme.warningGradient
                      : AppTheme.successGradient;

              return Column(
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
                          child: Text('Patient Report', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.picture_as_pdf_outlined, color: AppTheme.primaryColor),
                          onPressed: () => _showReportDialog(context),
                        ),
                      ],
                    ),
                  ),

                  // Patient header card (live data)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [riskColor.withOpacity(0.12), riskColor.withOpacity(0.06)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: riskColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(gradient: riskGradient, shape: BoxShape.circle),
                            child: Center(
                              child: Text(
                                patient.firstName[0] + patient.lastName[0],
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${patient.firstName} ${patient.lastName}',
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                Text(patient.surgeryType, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                                Text(patient.email, style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(gradient: riskGradient, borderRadius: BorderRadius.circular(20)),
                                child: Text(
                                  '${patient.latestRiskScore?.toStringAsFixed(0) ?? '--'}/100',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(patient.riskLevel.toUpperCase(),
                                  style: TextStyle(fontSize: 12, color: riskColor, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 500.ms),

                  const SizedBox(height: 16),

                  // Tabs
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: AppTheme.textMuted,
                      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      tabs: const [
                        Tab(text: 'Analysis'),
                        Tab(text: 'History'),
                        Tab(text: 'Chat'),
                        Tab(text: 'Profile'),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 12),

                  Expanded(
                    child: StreamBuilder<List<DailyCheckIn>>(
                      stream: Provider.of<AuthService>(context, listen: false)
                          .getPatientCheckins(patient.patientId),
                      builder: (context, snapshot) {
                        final checkins = snapshot.data ?? [];
                        final latest = checkins.isNotEmpty ? checkins.first : null;

                        return TabBarView(
                          controller: _tabController,
                          children: [
                            _buildAnalysisTab(latest, checkins, patient),
                            _buildHistoryTab(checkins),
                            DoctorChatScreen(
                              patientId: patient.patientId,
                              doctorId: patient.assignedDoctorId.isNotEmpty
                                  ? patient.assignedDoctorId
                                  : 'doc001',
                            ),
                            _buildPatientProfileTab(patient),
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
    );
  }

  Widget _buildAnalysisTab(DailyCheckIn? latestCheckIn, List<DailyCheckIn> allCheckins, PatientModel patient) {
    final riskData = allCheckins.length >= 2
        ? allCheckins.take(7).map((c) => c.riskScore).toList().reversed.toList()
        : [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, patient.latestRiskScore ?? 0.0];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Real risk trend
          RiskTrendChart(data: riskData).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 16),

          // Summary stats
          if (allCheckins.isNotEmpty) ...[
            Row(
              children: [
                _statCard('Total Check-ins', '${allCheckins.length}', Icons.fact_check_outlined, AppTheme.primaryColor),
                const SizedBox(width: 10),
                _statCard('Avg Risk', '${(allCheckins.map((c) => c.riskScore).reduce((a, b) => a + b) / allCheckins.length).toStringAsFixed(1)}%', Icons.analytics_outlined, AppTheme.warningColor),
                const SizedBox(width: 10),
                _statCard('High Risk Days', '${allCheckins.where((c) => c.riskLevel == 'high').length}', Icons.warning_amber_rounded, AppTheme.dangerColor),
              ],
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 16),
          ],

          const Text('Multi-Modal AI Insights', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 12),

          if (latestCheckIn == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.history_outlined, size: 48, color: AppTheme.textMuted.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    Text('No check-ins recorded yet', style: TextStyle(color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            )
          else ...[
            // Wound Analysis
            _analysisCard('Wound Analysis', Icons.healing_outlined, AppTheme.dangerGradient, [
              if (latestCheckIn.woundImageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    latestCheckIn.woundImageUrl!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 100,
                      color: AppTheme.bgCardLight,
                      child: const Center(child: Icon(Icons.broken_image_outlined, color: AppTheme.textMuted)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (latestCheckIn.woundAnalysis != null) ...[
                _metric('Visual Risk Index', '${latestCheckIn.woundAnalysis!.visualRiskIndex.toStringAsFixed(1)}/100', AppTheme.dangerColor),
                _metric('Granulation (Healing)', '${latestCheckIn.woundAnalysis!.granulation.toStringAsFixed(1)}%', AppTheme.primaryColor),
                _metric('Redness', '${latestCheckIn.woundAnalysis!.redness.toStringAsFixed(1)}%', AppTheme.warningColor),
                _metric('Est. Depth', '${latestCheckIn.woundAnalysis!.depth.toStringAsFixed(2)} cm', AppTheme.accentColor),
                _metric('Healing Score', '${latestCheckIn.woundAnalysis!.healingScore.toStringAsFixed(1)}/10', AppTheme.successColor),
                const SizedBox(height: 8),
                const Divider(color: AppTheme.borderColor),
                const SizedBox(height: 8),
              ],
              _metric('Reported Pain', '${latestCheckIn.painLevel}/10', AppTheme.dangerColor),
              _metric('Swelling', latestCheckIn.swelling ? 'Present ⚠️' : 'None ✓', AppTheme.warningColor),
              _metric('Discharge', latestCheckIn.discharge ? 'Present ⚠️' : 'None ✓', AppTheme.warningColor),
            ]).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

            const SizedBox(height: 12),

            // General Assessment & Gait
            _analysisCard('General Assessment & Gait', Icons.directions_walk_rounded, AppTheme.primaryGradient, [
              if (latestCheckIn.gaitVideoUrl != null) ...[
                _VideoCard(url: latestCheckIn.gaitVideoUrl!),
                const SizedBox(height: 12),
              ],
              if (latestCheckIn.gaitAnalysis != null) ...[
                _metric('Stride Length', '${latestCheckIn.gaitAnalysis!.strideLength.toStringAsFixed(2)} m', AppTheme.primaryColor),
                _metric('Step Time', '${latestCheckIn.gaitAnalysis!.stepTime.toStringAsFixed(2)} s', AppTheme.accentColor),
                _metric('Cadence', '${latestCheckIn.gaitAnalysis!.cadence.toStringAsFixed(0)} steps/min', AppTheme.warningColor),
                const SizedBox(height: 8),
                const Divider(color: AppTheme.borderColor),
                const SizedBox(height: 8),
              ],
              _metric('Final Risk Score (Combined)', '${latestCheckIn.riskScore.toStringAsFixed(1)}/100', latestCheckIn.riskScore > 60 ? AppTheme.dangerColor : (latestCheckIn.riskScore > 30 ? AppTheme.warningColor : AppTheme.successColor)),
              _metric('Mobility Status', latestCheckIn.mobilityStatus, AppTheme.primaryColor),
              _metric('Appetite Level', latestCheckIn.appetiteLevel, AppTheme.accentColor),
              _metric('Sleep Quality', '${latestCheckIn.sleepHours} hours', AppTheme.accentColor),
              _metric('Infection Signs', latestCheckIn.infectionSigns.isEmpty ? 'None' : latestCheckIn.infectionSigns.join(', '), AppTheme.dangerColor),
              _metric('Taking Medication', latestCheckIn.takingMedication ? 'Yes ✓' : 'No ⚠️', latestCheckIn.takingMedication ? AppTheme.successColor : AppTheme.dangerColor),
              _metric('Fever / Chills', latestCheckIn.feverChills ? 'Yes ⚠️' : 'No ✓', latestCheckIn.feverChills ? AppTheme.dangerColor : AppTheme.successColor),
              _metric('Vomiting', latestCheckIn.vomiting ? 'Yes ⚠️' : 'No ✓', latestCheckIn.vomiting ? AppTheme.dangerColor : AppTheme.successColor),
            ]).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

            const SizedBox(height: 12),

            // Voice Biomarkers
            _analysisCard('Voice Biomarkers', Icons.graphic_eq_rounded, AppTheme.successGradient, [
              if (latestCheckIn.voiceNoteUrl != null) ...[
                _AudioCard(url: latestCheckIn.voiceNoteUrl!),
                const SizedBox(height: 12),
              ],
              if (latestCheckIn.voiceAnalysis != null) ...[
                _metric('Audio Risk Index', '${latestCheckIn.voiceAnalysis!.audioRiskIndex.toStringAsFixed(1)}/100', AppTheme.warningColor),
                _metric('ML Inferred Pain', '${latestCheckIn.voiceAnalysis!.painLevel}/10', AppTheme.dangerColor),
                _metric('Stress Index', '${latestCheckIn.voiceAnalysis!.stressIndex.toStringAsFixed(1)}/100', AppTheme.accentColor),
                _metric('Vocal Jitter', '${latestCheckIn.voiceAnalysis!.vocalJitter.toStringAsFixed(2)}%', AppTheme.primaryColor),
                _metric('MFCC Signature', latestCheckIn.voiceAnalysis!.mfccFeatures, AppTheme.textSecondary),
                const SizedBox(height: 8),
                const Divider(color: AppTheme.borderColor),
                const SizedBox(height: 8),
              ],
              _metric('Recorded At', DateFormat('MMM dd, yyyy • h:mm a').format(latestCheckIn.submittedAt), AppTheme.textSecondary),
              if (latestCheckIn.patientQueries.isNotEmpty)
                _metric('Patient Query', latestCheckIn.patientQueries, AppTheme.primaryColor),
            ]).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
          ],

          const SizedBox(height: 16),

          // Doctor note box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor.withOpacity(0.1), AppTheme.secondaryColor.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.note_add_outlined, color: AppTheme.primaryColor, size: 18),
                    const SizedBox(width: 8),
                    Text("Add Doctor's Note", style: TextStyle(fontSize: 14, color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write clinical notes, observations, or recommendations...',
                    hintStyle: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppTheme.borderColor)),
                    filled: true,
                    fillColor: AppTheme.bgCardLight,
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.save_outlined, size: 16),
                      label: const Text('Save Note'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 16),
          _buildTreatmentPlanSection(patient).animate().fadeIn(delay: 500.ms),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab(List<DailyCheckIn> checkins) {
    if (checkins.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_outlined, size: 64, color: AppTheme.textMuted.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text('No check-in records yet', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: checkins.length,
      itemBuilder: (ctx, i) => _buildCheckInCard(checkins[i], i),
    );
  }

  Widget _buildCheckInCard(DailyCheckIn c, int index) {
    final riskColor = c.riskLevel == 'high'
        ? AppTheme.dangerColor
        : c.riskLevel == 'moderate'
            ? AppTheme.warningColor
            : AppTheme.accentColor;
    final df = DateFormat('MMM dd, yyyy • hh:mm a');

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.riskLevel == 'high' ? AppTheme.dangerColor.withOpacity(0.4) : AppTheme.borderColor),
          boxShadow: c.riskLevel == 'high'
              ? [BoxShadow(color: AppTheme.dangerColor.withOpacity(0.1), blurRadius: 8)]
              : null,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: riskColor.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                '${c.riskScore.toStringAsFixed(0)}',
                style: TextStyle(color: riskColor, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
          title: Text(
            df.format(c.submittedAt),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
          ),
          subtitle: Row(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(c.riskLevel.toUpperCase(),
                    style: TextStyle(fontSize: 10, color: riskColor, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text('Pain: ${c.painLevel}/10', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
          children: [
            const Divider(color: AppTheme.borderColor),
            const SizedBox(height: 4),
            _detailGrid([
              _detailItem('Final Risk', '${c.riskScore.toStringAsFixed(1)}/100', Icons.analytics_outlined),
              if (c.woundAnalysis != null) ...[
                _detailItem('Visual Risk', '${c.woundAnalysis!.visualRiskIndex.toStringAsFixed(1)}/100', Icons.visibility_outlined),
                _detailItem('Granulation', '${c.woundAnalysis!.granulation.toStringAsFixed(1)}%', Icons.healing_outlined),
                _detailItem('Depth', '${c.woundAnalysis!.depth.toStringAsFixed(2)} cm', Icons.layers_outlined),
                _detailItem('Redness', '${c.woundAnalysis!.redness.toStringAsFixed(1)}%', Icons.color_lens_outlined),
                _detailItem('Healing Score', '${c.woundAnalysis!.healingScore.toStringAsFixed(1)}/10', Icons.thumb_up_alt_outlined),
              ],
              if (c.voiceAnalysis != null) ...[
                _detailItem('Audio Risk', '${c.voiceAnalysis!.audioRiskIndex.toStringAsFixed(1)}/100', Icons.graphic_eq_outlined),
                _detailItem('ML Pain', '${c.voiceAnalysis!.painLevel}/10', Icons.smart_toy_outlined),
                _detailItem('Stress Index', '${c.voiceAnalysis!.stressIndex.toStringAsFixed(1)}/100', Icons.psychology_outlined),
                _detailItem('Jitter', '${c.voiceAnalysis!.vocalJitter.toStringAsFixed(2)}%', Icons.waves_outlined),
              ],
              if (c.gaitAnalysis != null) ...[
                _detailItem('Cadence', '${c.gaitAnalysis!.cadence.toStringAsFixed(0)} spm', Icons.directions_run_outlined),
              ],
              _detailItem('Reported Pain', '${c.painLevel}/10', Icons.thermostat_outlined),
              _detailItem('Sleep', '${c.sleepHours}h', Icons.bedtime_outlined),
              _detailItem('Mobility', c.mobilityStatus, Icons.directions_walk_rounded),
              _detailItem('Appetite', c.appetiteLevel, Icons.restaurant_outlined),
              _detailItem('Swelling', c.swelling ? 'Yes ⚠️' : 'No ✓', Icons.water_drop_outlined),
              _detailItem('Discharge', c.discharge ? 'Yes ⚠️' : 'No ✓', Icons.opacity_outlined),
              _detailItem('Fever', c.feverChills ? 'Yes ⚠️' : 'No ✓', Icons.device_thermostat_outlined),
              _detailItem('Vomiting', c.vomiting ? 'Yes ⚠️' : 'No ✓', Icons.sick_outlined),
              _detailItem('Medication', c.takingMedication ? 'Yes ✓' : 'No ⚠️', Icons.medication_outlined),
            ]),
            if (c.infectionSigns.isNotEmpty) ...[
              const SizedBox(height: 8),
              _metric('Infection Signs', c.infectionSigns.join(', '), AppTheme.dangerColor),
            ],
            if (c.patientQueries.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Patient Note', style: TextStyle(fontSize: 11, color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(c.patientQueries, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                  ],
                ),
              ),
            ],
            // Media
            if (c.woundImageUrl != null) ...[
              const SizedBox(height: 8),
              Row(children: [Icon(Icons.image_outlined, size: 14, color: AppTheme.textMuted), const SizedBox(width: 4), Text('Wound image attached', style: TextStyle(fontSize: 12, color: AppTheme.textMuted))]),
            ],
            if (c.gaitVideoUrl != null) ...[
              const SizedBox(height: 4),
              Row(children: [Icon(Icons.videocam_outlined, size: 14, color: AppTheme.textMuted), const SizedBox(width: 4), Text('Gait video attached', style: TextStyle(fontSize: 12, color: AppTheme.textMuted))]),
            ],
            if (c.voiceNoteUrl != null) ...[
              const SizedBox(height: 4),
              Row(children: [Icon(Icons.mic_outlined, size: 14, color: AppTheme.textMuted), const SizedBox(width: 4), Text('Voice note attached', style: TextStyle(fontSize: 12, color: AppTheme.textMuted))]),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 50 * index), duration: 400.ms);
  }

  Widget _detailGrid(List<Widget> items) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items,
    );
  }

  Widget _detailItem(String label, String value, IconData icon) {
    return Container(
      width: (MediaQuery.of(context).size.width - 96) / 2,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCardLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _analysisCard(String title, IconData icon, LinearGradient gradient, List<Widget> metrics) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppTheme.borderColor),
          const SizedBox(height: 8),
          ...metrics,
        ],
      ),
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(width: 4, height: 4, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildPatientProfileTab(PatientModel patient) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _infoCard('Personal Info', Icons.person_outline_rounded, [
            _row('Name', '${patient.firstName} ${patient.lastName}'),
            _row('Gender', patient.gender.isNotEmpty ? patient.gender : 'N/A'),
            _row('Age', patient.age != null ? '${patient.age} yrs' : 'N/A'),
            _row('Phone', patient.phoneNumber.isNotEmpty ? patient.phoneNumber : 'N/A'),
            _row('Email', patient.email),
          ]),
          const SizedBox(height: 12),
          _infoCard('Health Metrics', Icons.monitor_weight_outlined, [
            _row('Height', patient.height != null ? '${patient.height?.toStringAsFixed(1)} cm' : 'N/A'),
            _row('Weight', patient.weight != null ? '${patient.weight?.toStringAsFixed(1)} kg' : 'N/A'),
            if (patient.bmi != null) _bmiRow(patient.bmi!),
            _row('Diabetes', patient.hasDiabetes ? 'Yes ⚠️' : 'No ✓'),
          ]),
          const SizedBox(height: 12),
          _infoCard('Medical Info', Icons.medical_information_outlined, [
            _row('Surgery Type', patient.surgeryType.isNotEmpty ? patient.surgeryType : 'N/A'),
            _row('Medical Record', patient.medicalRecordName.isNotEmpty ? patient.medicalRecordName : 'N/A'),
            _row('Risk Level', patient.riskLevel.toUpperCase()),
            _row('Risk Score', '${patient.latestRiskScore?.toStringAsFixed(1) ?? '--'}/100'),
            _row('Assigned Doctor', 'Dr. Koushik P'),
          ]),
          const SizedBox(height: 12),
          _infoCard('Emergency Contact', Icons.emergency_outlined, [
            _row('Name', patient.emergencyContactName.isNotEmpty ? patient.emergencyContactName : 'N/A'),
            _row('Phone', patient.emergencyContactPhone.isNotEmpty ? patient.emergencyContactPhone : 'N/A'),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoCard(String title, IconData icon, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          const Divider(color: AppTheme.borderColor),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _bmiRow(double bmi) {
    Color bmiColor;
    String bmiLabel;

    if (bmi < 18.5) {
      bmiColor = AppTheme.warningColor; // Underweight
      bmiLabel = 'Underweight';
    } else if (bmi >= 18.5 && bmi <= 24.9) {
      bmiColor = AppTheme.successColor; // Normal/Healthy
      bmiLabel = 'Healthy';
    } else if (bmi >= 25.0 && bmi <= 29.9) {
      bmiColor = AppTheme.warningColor; // Overweight
      bmiLabel = 'Overweight';
    } else {
      bmiColor = AppTheme.dangerColor; // Obese
      bmiLabel = 'Obese';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const SizedBox(width: 90, child: Text('BMI', style: TextStyle(fontSize: 13, color: AppTheme.textMuted))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: bmiColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(
              '${bmi.toStringAsFixed(1)} ($bmiLabel)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: bmiColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 16),
              const Text('Generate Report', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              const Text('Generate a comprehensive PDF recovery report for this patient.', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.textSecondary, side: const BorderSide(color: AppTheme.borderColor), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final authService = Provider.of<AuthService>(context, listen: false);
                        final checkins = await authService.getPatientCheckins(widget.patient.patientId).first;
                        await PdfService.generatePatientReport(widget.patient, checkins);
                        if (mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: const Text('Generate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTreatmentPlanSection(PatientModel patient) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Treatment Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            TextButton.icon(
              onPressed: () => _showAddTaskDialog(context, patient.patientId, patient.assignedDoctorId),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Task', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<DailyTask>>(
          stream: Provider.of<AuthService>(context, listen: false).getPatientTasks(patient.patientId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
            }
            final tasks = snapshot.data ?? [];
            if (tasks.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: const Text('No active treatment tasks.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)),
              );
            }
            return Column(
              children: tasks.map((task) => _buildTaskCard(task)).toList(),
            );
          }
        ),
      ],
    );
  }

  Widget _buildTaskCard(DailyTask task) {
    IconData icon;
    Color color;
    if (task.type == 'medication') {
      icon = Icons.medication_outlined;
      color = AppTheme.primaryColor;
    } else {
      icon = Icons.healing_outlined;
      color = AppTheme.warningColor; 
    }

    String statusText;
    Color statusColor;
    if (task.status == 'approved') {
      statusText = 'Completed ✅';
      statusColor = AppTheme.successColor;
    } else if (task.status == 'rejected') {
      statusText = 'Rejected ❌';
      statusColor = AppTheme.dangerColor;
    } else if (task.status == 'proof_sent') {
      statusText = 'Proof Sent ⏳';
      statusColor = AppTheme.warningColor;
    } else {
      statusText = 'Pending';
      statusColor = AppTheme.textMuted;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCardLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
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
                Text(task.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(task.type.toUpperCase(), style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, letterSpacing: 0.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withOpacity(0.3)),
            ),
            child: Text(statusText, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context, String patientId, String doctorId) {
    String selectedType = 'medication';
    final TextEditingController titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppTheme.bgCard,
            title: const Text('Add Treatment Task', style: TextStyle(color: AppTheme.textPrimary)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedType,
                  dropdownColor: AppTheme.bgCardLight,
                  decoration: InputDecoration(
                    labelText: 'Task Type',
                    labelStyle: const TextStyle(color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.bgDark,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'medication', child: Text('Medication (Indian Std)', style: TextStyle(color: AppTheme.textPrimary))),
                    DropdownMenuItem(value: 'dressing', child: Text('Dressing Method', style: TextStyle(color: AppTheme.textPrimary))),
                  ],
                  onChanged: (val) => setDialogState(() => selectedType = val!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Task Description',
                    hintText: 'e.g. Dolo 650mg, Betadine Dressing',
                    hintStyle: const TextStyle(color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.bgDark,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                onPressed: () async {
                  if (titleController.text.trim().isEmpty) return;
                  final task = DailyTask(
                    taskId: '',
                    patientId: patientId,
                    doctorId: doctorId,
                    title: titleController.text.trim(),
                    type: selectedType,
                    createdAt: DateTime.now(),
                  );
                  await Provider.of<AuthService>(context, listen: false).addDailyTask(task);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Assign Task', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        }
      ),
    );
  }
}

class _VideoCard extends StatefulWidget {
  final String url;
  const _VideoCard({required this.url});

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() => _initialized = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const Center(child: CircularProgressIndicator());
    return Column(
      children: [
        AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              VideoPlayer(_controller),
              VideoProgressIndicator(_controller, allowScrubbing: true),
              Center(
                child: IconButton(
                  icon: Icon(_controller.value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.white, size: 50),
                  onPressed: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AudioCard extends StatefulWidget {
  final String url;
  const _AudioCard({required this.url});

  @override
  State<_AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends State<_AudioCard> {
  final _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppTheme.bgCardLight, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          IconButton(
            icon: Icon(_isPlaying ? Icons.stop_circle : Icons.play_circle, color: AppTheme.primaryColor),
            onPressed: () async {
              if (_isPlaying) {
                await _player.stop();
                setState(() => _isPlaying = false);
              } else {
                await _player.play(UrlSource(widget.url));
                setState(() => _isPlaying = true);
                _player.onPlayerComplete.listen((_) => setState(() => _isPlaying = false));
              }
            },
          ),
          const Expanded(child: Text('Voice Message', style: TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
