import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/mock_data_service.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class PatientCheckinScreen extends StatefulWidget {
  const PatientCheckinScreen({super.key});

  @override
  State<PatientCheckinScreen> createState() => _PatientCheckinScreenState();
}

class _PatientCheckinScreenState extends State<PatientCheckinScreen> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Media upload state
  File? _woundImage;
  File? _gaitVideo;
  String? _voicePath;
  bool _isRecording = false;
  final _audioRecorder = AudioRecorder();
  final _picker = ImagePicker();

  // Upload URLs
  String? _woundImageUrl;
  String? _gaitVideoUrl;
  String? _voiceNoteUrl;

  // ML Simulations (generated before review step)
  WoundAnalysis? _simulatedWoundAnalysis;
  VoiceAnalysis? _simulatedVoiceAnalysis;

  // Questionnaire answers
  bool _vomiting = false;
  int _painLevel = 0;
  String _mobilityStatus = 'Yes';
  bool _swelling = false;
  bool _discharge = false;
  double _sleepHours = 7;
  bool _feverChills = false;
  bool _takingMedication = true;
  String _appetiteLevel = 'Good';
  List<String> _infectionSigns = [];
  final _queriesController = TextEditingController();

  @override
  void dispose() {
    _queriesController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _pickWoundImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() => _woundImage = File(image.path));
    }
  }

  Future<void> _pickGaitVideo(ImageSource source) async {
    final XFile? video = await _picker.pickVideo(source: source, maxDuration: const Duration(seconds: 15));
    if (video != null) {
      setState(() => _gaitVideo = File(video.path));
    }
  }

  void _showMediaSourcePicker(BuildContext context, bool isVideo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppTheme.bgDark,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(isVideo ? 'Upload Gait Video' : 'Upload Wound Image', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _sourceOption(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  color: AppTheme.dangerColor,
                  onTap: () {
                    Navigator.pop(ctx);
                    if (isVideo) _pickGaitVideo(ImageSource.camera);
                    else _pickWoundImage(ImageSource.camera);
                  },
                ),
                _sourceOption(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  color: AppTheme.primaryColor,
                  onTap: () {
                    Navigator.pop(ctx);
                    if (isVideo) _pickGaitVideo(ImageSource.gallery);
                    else _pickWoundImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sourceOption({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: color.withOpacity(0.3))),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _voicePath = path;
      });
    } else {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path = '${directory.path}/voice_checkin_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() {
          _isRecording = true;
          _voicePath = null;
        });
      }
    }
  }

  void _showAudioSourcePicker(BuildContext context) {
    if (_isRecording) {
      _toggleRecording();
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppTheme.bgDark,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textMuted.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text('Upload Voice Note', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _sourceOption(
                  icon: Icons.mic_rounded,
                  label: 'Record',
                  color: AppTheme.dangerColor,
                  onTap: () {
                    Navigator.pop(ctx);
                    _toggleRecording();
                  },
                ),
                _sourceOption(
                  icon: Icons.audio_file_outlined,
                  label: 'Choose File',
                  color: AppTheme.primaryColor,
                  onTap: () async {
                    Navigator.pop(ctx);
                    FilePickerResult? result = await FilePicker.platform.pickFiles(
                      type: FileType.audio,
                    );
                    if (result != null && result.files.single.path != null) {
                      setState(() {
                        _voicePath = result.files.single.path;
                        _isRecording = false;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> _submitCheckIn() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final storageService = Provider.of<StorageService>(context, listen: false);

    if (authService.currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Upload Media if present
      if (_woundImage != null) {
        debugPrint('Uploading wound image: ${_woundImage!.path}');
        _woundImageUrl = await storageService.uploadFile(_woundImage!, 'checkins/${authService.currentUserId}/wound_images');
        debugPrint('Wound image uploaded: $_woundImageUrl');
      }
      if (_gaitVideo != null) {
        debugPrint('Uploading gait video: ${_gaitVideo!.path}');
        _gaitVideoUrl = await storageService.uploadFile(_gaitVideo!, 'checkins/${authService.currentUserId}/gait_videos');
        debugPrint('Gait video uploaded: $_gaitVideoUrl');
      }
      if (_voicePath != null) {
        debugPrint('Uploading voice note: $_voicePath');
        _voiceNoteUrl = await storageService.uploadFile(File(_voicePath!), 'checkins/${authService.currentUserId}/voice_notes');
        debugPrint('Voice note uploaded: $_voiceNoteUrl');
      }

      // 2. Prepare ML Parameters (already simulated during step transition)
      final double questionnaireScore = _calculateRiskScore();
      double finalTotalScore = questionnaireScore;
      
      if (_simulatedWoundAnalysis != null && _simulatedVoiceAnalysis != null) {
        finalTotalScore = (questionnaireScore * 0.4) + (_simulatedWoundAnalysis!.visualRiskIndex * 0.4) + (_simulatedVoiceAnalysis!.audioRiskIndex * 0.2);
      } else if (_simulatedWoundAnalysis != null) {
        finalTotalScore = (questionnaireScore * 0.5) + (_simulatedWoundAnalysis!.visualRiskIndex * 0.5);
      } else if (_simulatedVoiceAnalysis != null) {
        finalTotalScore = (questionnaireScore * 0.7) + (_simulatedVoiceAnalysis!.audioRiskIndex * 0.3);
      }

      // 4. Prepare Check-In Data
      final checkIn = DailyCheckIn(
        checkinId: '', // Firebase will generate
        patientId: authService.currentUserId!,
        submittedAt: DateTime.now(),
        vomiting: _vomiting,
        painLevel: _painLevel,
        mobilityStatus: _mobilityStatus,
        swelling: _swelling,
        discharge: _discharge,
        sleepHours: _sleepHours.toInt(),
        feverChills: _feverChills,
        takingMedication: _takingMedication,
        appetiteLevel: _appetiteLevel,
        infectionSigns: _infectionSigns,
        patientQueries: _queriesController.text,
        woundAnalysis: _simulatedWoundAnalysis,
        voiceAnalysis: _simulatedVoiceAnalysis,
        gaitAnalysis: _gaitVideo != null ? MockDataService.getMockGaitAnalysis() : null,
        riskScore: finalTotalScore.clamp(0.0, 100.0), 
        riskLevel: finalTotalScore > 60 ? 'high' : (finalTotalScore > 30 ? 'moderate' : 'low'),
        woundImageUrl: _woundImageUrl,
        gaitVideoUrl: _gaitVideoUrl,
        voiceNoteUrl: _voiceNoteUrl,
      );

      // 5. Submit to Firestore
      final result = await authService.submitDailyCheckIn(checkIn);

      if (result['success']) {
        _showSuccessDialog();
      } else {
        throw Exception(result['error']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submission failed: $e'), backgroundColor: AppTheme.dangerColor),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  double _calculateRiskScore() {
    double score = 0;
    if (_vomiting) score += 20;
    score += (_painLevel * 5);
    if (_swelling) score += 15;
    if (_discharge) score += 25;
    if (_feverChills) score += 30;
    if (!_takingMedication) score += 10;
    if (_appetiteLevel == 'Poor') score += 10;
    if (_infectionSigns.isNotEmpty && !_infectionSigns.contains('None')) score += 20;
    
    return score.clamp(0, 100);
  }

  String _calculateRiskLevel() {
    final score = _calculateRiskScore();
    if (score > 60) return 'high';
    if (score > 30) return 'moderate';
    return 'low';
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(gradient: AppTheme.successGradient, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'Check-In Submitted!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your daily health data has been sent to your doctor. AI analysis is in progress...',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Divider(color: AppTheme.borderColor),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome_outlined, color: AppTheme.primaryColor, size: 14),
                  const SizedBox(width: 6),
                  Text('AI Risk Analysis: In Progress', style: TextStyle(fontSize: 12, color: AppTheme.primaryColor)),
                ],
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: 'Back to Dashboard',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppTheme.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Daily Check-In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                          Text('Step ${_currentStep + 1} of 3', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.health_and_safety_outlined, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              // Step indicators
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(3, (i) {
                    final isActive = i == _currentStep;
                    final isDone = i < _currentStep;
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: isDone || isActive ? AppTheme.primaryGradient : null,
                          color: isDone || isActive ? null : AppTheme.bgCardLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 8),

              // Step labels
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _stepLabel('Upload Media', 0),
                    _stepLabel('Health Questions', 1),
                    _stepLabel('Review & Submit', 2),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      if (_currentStep == 0) ..._buildMediaUploadStep(),
                      if (_currentStep == 1) ..._buildQuestionnaireStep(),
                      if (_currentStep == 2) ..._buildReviewStep(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentStep--),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textPrimary,
                            side: const BorderSide(color: AppTheme.borderColor),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        text: _currentStep < 2 ? 'Next' : 'Submit Check-In',
                        onPressed: () {
                          if (_currentStep == 0) {
                            if (_woundImage == null && _gaitVideo == null && _voicePath == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please upload at least one media file (Image, Video, or Audio) to proceed.'),
                                  backgroundColor: AppTheme.dangerColor,
                                ),
                              );
                              return;
                            }
                            setState(() => _currentStep++);
                          } else if (_currentStep == 1) {
                            // Transitioning from questions to review
                            setState(() {
                              if (_woundImage != null || _gaitVideo != null) {
                                _simulatedWoundAnalysis = MockDataService.simulateWoundAnalysis(_painLevel, _discharge, _swelling);
                              } else {
                                _simulatedWoundAnalysis = null;
                              }
                              if (_voicePath != null) {
                                _simulatedVoiceAnalysis = MockDataService.simulateVoiceAnalysis(_painLevel);
                              } else {
                                _simulatedVoiceAnalysis = null;
                              }
                              _currentStep++;
                            });
                          } else {
                            _submitCheckIn();
                          }
                        },
                        isLoading: _isSubmitting,
                        icon: _currentStep < 2 ? Icons.arrow_forward_rounded : Icons.send_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepLabel(String label, int step) {
    final isActive = _currentStep == step;
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        color: isActive ? AppTheme.primaryColor : AppTheme.textMuted,
        fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  List<Widget> _buildMediaUploadStep() {
    return [
      _uploadCard(
        title: 'Wound Image',
        subtitle: 'Take a clear photo or select from gallery',
        icon: Icons.photo_camera_outlined,
        isUploaded: _woundImage != null,
        onTap: () => _showMediaSourcePicker(context, false),
        gradient: AppTheme.dangerGradient,
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),

      const SizedBox(height: 12),

      _uploadCard(
        title: 'Gait Video',
        subtitle: 'Record or upload a 10s walking video',
        icon: Icons.videocam_outlined,
        isUploaded: _gaitVideo != null,
        onTap: () => _showMediaSourcePicker(context, true),
        gradient: AppTheme.primaryGradient,
      ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1),

      const SizedBox(height: 12),

      GestureDetector(
        onTap: () => _showAudioSourcePicker(context),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isRecording ? AppTheme.dangerColor : (_voicePath != null ? AppTheme.accentColor : AppTheme.borderColor),
              width: _isRecording ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: _isRecording ? AppTheme.dangerGradient : AppTheme.successGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isRecording ? 'Recording...' : (_voicePath != null ? 'Voice Ready ✓' : 'Voice Note'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _isRecording ? AppTheme.dangerColor : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _isRecording ? 'Tap to stop recording' : 'Record or upload an audio clip',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              if (_voicePath != null && !_isRecording)
                const Icon(Icons.check_circle_rounded, color: AppTheme.accentColor, size: 24),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1),

      const SizedBox(height: 12),

      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Media uploads are processed by AI for risk analysis. All data is encrypted.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 300.ms),
    ];
  }

  Widget _uploadCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required VoidCallback onTap,
    required LinearGradient gradient,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isUploaded ? AppTheme.accentColor : AppTheme.borderColor, width: isUploaded ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: isUploaded ? AppTheme.successGradient : gradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isUploaded ? 'Done ✓' : 'Upload',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildQuestionnaireStep() {
    return [
      _questionCard(
        'Q1. Are you experiencing nausea or vomiting?',
        Row(
          children: [
            _boolButton('No', !_vomiting, () => setState(() => _vomiting = false)),
            const SizedBox(width: 8),
            _boolButton('Yes', _vomiting, () => setState(() => _vomiting = true)),
          ],
        ),
        1,
      ),
      _questionCard(
        'Q2. Pain level (0=No pain, 10=Extreme)',
        Column(
          children: [
            Slider(
              value: _painLevel.toDouble(),
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: _painLevel > 6 ? AppTheme.dangerColor : _painLevel > 3 ? AppTheme.warningColor : AppTheme.accentColor,
              onChanged: (v) => setState(() => _painLevel = v.toInt()),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('0 - No pain', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                Text('Level: $_painLevel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                Text('10 - Extreme', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ],
        ),
        2,
      ),
      _questionCard(
        'Q3. Can you walk without assistance?',
        Row(
          children: [
            _choiceButton('Yes', _mobilityStatus == 'Yes', () => setState(() => _mobilityStatus = 'Yes')),
            const SizedBox(width: 8),
            _choiceButton('Partial', _mobilityStatus == 'Partial', () => setState(() => _mobilityStatus = 'Partial')),
            const SizedBox(width: 8),
            _choiceButton('No', _mobilityStatus == 'No', () => setState(() => _mobilityStatus = 'No')),
          ],
        ),
        3,
      ),
      _questionCard(
        'Q4. Any unusual swelling?',
        Row(children: [
          _boolButton('No', !_swelling, () => setState(() => _swelling = false)),
          const SizedBox(width: 8),
          _boolButton('Yes', _swelling, () => setState(() => _swelling = true)),
        ]),
        4,
      ),
      _questionCard(
        'Q5. Wound discharge detected?',
        Row(children: [
          _boolButton('No', !_discharge, () => setState(() => _discharge = false)),
          const SizedBox(width: 8),
          _boolButton('Yes', _discharge, () => setState(() => _discharge = true)),
        ]),
        5,
      ),
      _questionCard(
        'Q6. Hours of sleep last night',
        Slider(
          value: _sleepHours,
          min: 0,
          max: 12,
          divisions: 12,
          activeColor: AppTheme.primaryColor,
          onChanged: (v) => setState(() => _sleepHours = v),
          label: '${_sleepHours.toInt()} hrs',
        ),
        6,
      ),
      _questionCard(
        'Q7. Fever or chills?',
        Row(children: [
          _boolButton('No', !_feverChills, () => setState(() => _feverChills = false)),
          const SizedBox(width: 8),
          _boolButton('Yes', _feverChills, () => setState(() => _feverChills = true)),
        ]),
        7,
      ),
      _questionCard(
        'Q8. Taking medications as prescribed?',
        Row(children: [
          _boolButton('Yes', _takingMedication, () => setState(() => _takingMedication = true)),
          const SizedBox(width: 8),
          _boolButton('No', !_takingMedication, () => setState(() => _takingMedication = false)),
        ]),
        8,
      ),
      _questionCard(
        'Q9. Appetite today?',
        Row(children: [
          _choiceButton('Good', _appetiteLevel == 'Good', () => setState(() => _appetiteLevel = 'Good')),
          const SizedBox(width: 8),
          _choiceButton('Fair', _appetiteLevel == 'Fair', () => setState(() => _appetiteLevel = 'Fair')),
          const SizedBox(width: 8),
          _choiceButton('Poor', _appetiteLevel == 'Poor', () => setState(() => _appetiteLevel = 'Poor')),
        ]),
        9,
      ),
      _questionCard(
        'Q10. Any signs of infection?',
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Redness', 'Warmth', 'Pus', 'Odor', 'None'].map((sign) {
            final selected = _infectionSigns.contains(sign);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (sign == 'None') {
                    _infectionSigns = ['None'];
                  } else {
                    _infectionSigns.remove('None');
                    if (selected) {
                      _infectionSigns.remove(sign);
                    } else {
                      _infectionSigns.add(sign);
                    }
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: selected ? AppTheme.primaryGradient : null,
                  color: selected ? null : AppTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected ? Colors.transparent : AppTheme.borderColor),
                ),
                child: Text(sign, style: TextStyle(fontSize: 13, color: selected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              ),
            );
          }).toList(),
        ),
        10,
      ),
      _questionCard(
        'Additional queries for your doctor (Optional)',
        CustomTextField(
          controller: _queriesController,
          label: '',
          hint: 'Type any concerns or questions...',
          icon: Icons.edit_note_outlined,
          maxLines: 3,
        ),
        0,
      ),
    ];
  }

  Widget _questionCard(String question, Widget answerWidget, int qNum) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
          const SizedBox(height: 12),
          answerWidget,
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: qNum * 50), duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _boolButton(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppTheme.primaryGradient : null,
            color: selected ? null : AppTheme.bgCardLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? Colors.transparent : AppTheme.borderColor),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: selected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _choiceButton(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppTheme.primaryGradient : null,
            color: selected ? null : AppTheme.bgCardLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? Colors.transparent : AppTheme.borderColor),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: selected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildReviewStep() {
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryColor.withOpacity(0.1), AppTheme.secondaryColor.withOpacity(0.05)],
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
                Icon(Icons.summarize_outlined, color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                const Text('Check-In Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppTheme.borderColor),
            const SizedBox(height: 12),

            _reviewSection('Media Uploads', [
              '${_woundImage != null ? '✅' : '❌'} Wound Image',
              '${_gaitVideo != null ? '✅' : '❌'} Gait Video',
              '${_voicePath != null ? '✅' : '❌'} Voice Recording',
            ]),

            const SizedBox(height: 12),

            _reviewSection('Health Status', [
              'Pain Level: $_painLevel/10',
              'Mobility: $_mobilityStatus',
              'Sleep: ${_sleepHours.toInt()} hours',
              'Appetite: $_appetiteLevel',
              if (_vomiting) '⚠️ Nausea/Vomiting reported',
              if (_swelling) '⚠️ Swelling reported',
              if (_discharge) '⚠️ Discharge reported',
              if (_feverChills) '⚠️ Fever/Chills reported',
            ]),

            if (_infectionSigns.isNotEmpty && !_infectionSigns.contains('None')) ...[
              const SizedBox(height: 12),
              _reviewSection('Infection Signs', _infectionSigns),
            ],

            if (_simulatedWoundAnalysis != null || _simulatedVoiceAnalysis != null) ...[
              const SizedBox(height: 12),
              _reviewSection('AI Prediction Preview', [
                if (_simulatedWoundAnalysis != null) ...[
                  'Visual Risk Index: ${_simulatedWoundAnalysis!.visualRiskIndex.toStringAsFixed(1)}/100',
                  'Est. Depth: ${_simulatedWoundAnalysis!.depth.toStringAsFixed(2)} cm',
                  'Granulation: ${_simulatedWoundAnalysis!.granulation.toStringAsFixed(1)}%',
                  'Redness: ${_simulatedWoundAnalysis!.redness.toStringAsFixed(1)}%',
                  'Healing Score: ${_simulatedWoundAnalysis!.healingScore.toStringAsFixed(1)}/10',
                ],
                if (_simulatedVoiceAnalysis != null) ...[
                  if (_simulatedWoundAnalysis != null) ' ', // Spacer block
                  'Audio Risk Index: ${_simulatedVoiceAnalysis!.audioRiskIndex.toStringAsFixed(1)}/100',
                  'Stress Index: ${_simulatedVoiceAnalysis!.stressIndex.toStringAsFixed(1)}/100',
                  'Vocal Jitter: ${_simulatedVoiceAnalysis!.vocalJitter.toStringAsFixed(2)}%',
                  'MFCC Signature: ${_simulatedVoiceAnalysis!.mfccFeatures}',
                  'ML Inferred Pain: ${_simulatedVoiceAnalysis!.painLevel}/10',
                ],
              ]),
            ],
          ],
        ),
      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),

      const SizedBox(height: 16),

      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome_outlined, color: AppTheme.primaryColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Upon submission, our AI will analyze your data and generate a risk score. Your doctor will be notified.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms),
    ];
  }

  Widget _reviewSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
        const SizedBox(height: 6),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(item, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          );
        }).toList(),
      ],
    );
  }
}
