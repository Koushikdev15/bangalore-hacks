import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';

class AiAnalysisCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final LinearGradient iconGradient;
  final WoundAnalysis? analysis;
  final GaitAnalysis? gaitAnalysis;
  final VoiceAnalysis? voiceAnalysis;

  const AiAnalysisCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconGradient,
    this.analysis,
    this.gaitAnalysis,
    this.voiceAnalysis,
  });

  @override
  State<AiAnalysisCard> createState() => _AiAnalysisCardState();
}

class _AiAnalysisCardState extends State<AiAnalysisCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: widget.iconGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getSubtitle(),
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                // Risk score badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: widget.iconGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_getRiskScore().toStringAsFixed(0)}%',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textMuted, size: 20),
                ),
              ],
            ),

            if (_expanded) ...[
              const SizedBox(height: 16),
              const Divider(color: AppTheme.borderColor),
              const SizedBox(height: 12),
              ..._buildDetails(),
            ],
          ],
        ),
      ),
    );
  }

  String _getSubtitle() {
    if (widget.analysis != null) return 'Based on latest wound image';
    if (widget.gaitAnalysis != null) return 'Based on gait video analysis';
    if (widget.voiceAnalysis != null) return 'Based on voice recording';
    return 'AI Analysis';
  }

  double _getRiskScore() {
    if (widget.analysis != null) return widget.analysis!.visualRiskIndex;
    if (widget.voiceAnalysis != null) return widget.voiceAnalysis!.audioRiskIndex;
    return 0; // Gait no longer has individual risk score
  }

  List<Widget> _buildDetails() {
    if (widget.analysis != null) {
      return [
        _metricRow('Visual Risk Index', '${widget.analysis!.visualRiskIndex.toStringAsFixed(1)}/100', AppTheme.dangerColor),
        _metricRow('Granulation (Healing)', '${widget.analysis!.granulation.toStringAsFixed(1)}%', AppTheme.primaryColor),
        _metricRow('Redness', '${widget.analysis!.redness.toStringAsFixed(1)}%', AppTheme.warningColor),
        _metricRow('Est. Depth', '${widget.analysis!.depth.toStringAsFixed(2)} cm', AppTheme.accentColor),
        _metricRow('Healing Score', '${widget.analysis!.healingScore.toStringAsFixed(1)}/10', AppTheme.successColor),
      ];
    }
    if (widget.gaitAnalysis != null) {
      return [
        _metricRow('Stride Length', '${widget.gaitAnalysis!.strideLength.toStringAsFixed(2)} m', AppTheme.primaryColor),
        _metricRow('Step Time', '${widget.gaitAnalysis!.stepTime.toStringAsFixed(2)} s', AppTheme.accentColor),
        _metricRow('Cadence', '${widget.gaitAnalysis!.cadence.toStringAsFixed(0)} spm', AppTheme.successColor),
      ];
    }
    if (widget.voiceAnalysis != null) {
      return [
        _metricRow('Audio Risk Index', '${widget.voiceAnalysis!.audioRiskIndex.toStringAsFixed(1)}/100', AppTheme.warningColor),
        _metricRow('ML Inferred Pain', '${widget.voiceAnalysis!.painLevel}/10', AppTheme.dangerColor),
        _metricRow('Stress Index', '${widget.voiceAnalysis!.stressIndex.toStringAsFixed(1)}/100', AppTheme.accentColor),
        _metricRow('Vocal Jitter', '${widget.voiceAnalysis!.vocalJitter.toStringAsFixed(2)}%', AppTheme.primaryColor),
        _metricRow('MFCC Signature', widget.voiceAnalysis!.mfccFeatures, AppTheme.textSecondary),
      ];
    }
    return [];
  }

  Widget _metricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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
}
