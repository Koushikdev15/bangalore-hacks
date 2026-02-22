import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';

class RiskGaugeWidget extends StatefulWidget {
  final double riskScore;
  final String riskLevel;

  const RiskGaugeWidget({
    super.key,
    required this.riskScore,
    required this.riskLevel,
  });

  @override
  State<RiskGaugeWidget> createState() => _RiskGaugeWidgetState();
}

class _RiskGaugeWidgetState extends State<RiskGaugeWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = Tween<double>(begin: 0, end: widget.riskScore).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _riskColor {
    if (widget.riskScore <= 30) return AppTheme.successColor;
    if (widget.riskScore <= 70) return AppTheme.warningColor;
    return AppTheme.dangerColor;
  }

  LinearGradient get _riskGradient {
    if (widget.riskScore <= 30) return AppTheme.successGradient;
    if (widget.riskScore <= 70) return AppTheme.warningGradient;
    return AppTheme.dangerGradient;
  }

  String get _riskLabel {
    if (widget.riskScore <= 30) return 'Low Risk';
    if (widget.riskScore <= 70) return 'Moderate Risk';
    return 'High Risk';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: _riskColor.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recovery Risk Score',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => _riskGradient.createShader(bounds),
                        child: AnimatedBuilder(
                          animation: _animation,
                          builder: (ctx, _) => Text(
                            '${_animation.value.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          '/100',
                          style: TextStyle(fontSize: 18, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                width: 120,
                height: 120,
                child: _buildCircularGauge(),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Risk level progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: widget.riskScore / 100,
              backgroundColor: AppTheme.bgCardLight,
              valueColor: AlwaysStoppedAnimation(_riskColor),
              minHeight: 8,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: _riskGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _riskLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.psychology_outlined, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text('AI Confidence: 87.5%', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircularGauge() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (ctx, _) {
        return CustomPaint(
          painter: _GaugePainter(
            value: _animation.value / 100,
            color: _riskColor,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.health_and_safety_outlined, color: _riskColor, size: 24),
                const SizedBox(height: 4),
                Text(
                  widget.riskLevel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _riskColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final Color color;

  _GaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background arc
    final bgPaint = Paint()
      ..color = AppTheme.bgCardLight
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Add glow
    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    const startAngle = -3.14 / 2;
    final sweepAngle = 2 * 3.14 * value;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      glowPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.color != color;
}
