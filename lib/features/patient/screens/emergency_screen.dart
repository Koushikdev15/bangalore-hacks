import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/mock_data_service.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  void _callNumber(BuildContext context, String phone) {
    // TODO: Uncomment when url_launcher is re-added to pubspec.yaml
    // final uri = Uri.parse('tel:$phone');
    // if (await canLaunchUrl(uri)) { await launchUrl(uri); }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling $phone...'),
        backgroundColor: AppTheme.dangerColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = MockDataService.getEmergencyContacts();
    final hospitals = contacts.where((c) => c['type'] == 'hospital').toList();
    final ambulances = contacts.where((c) => c['type'] == 'ambulance').toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SOS Button
          GestureDetector(
            onTap: () => _callNumber(context, '112'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                gradient: AppTheme.dangerGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.dangerColor.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 44),
                  ),
                  const SizedBox(height: 12),
                  const Text('🚨 SOS EMERGENCY', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text('Tap to call 112', style: TextStyle(fontSize: 14, color: Colors.white70)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Sends your GPS location & medical record', style: TextStyle(fontSize: 12, color: Colors.white)),
                  ),
                ],
              ),
            ),
          )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.1)),

          const SizedBox(height: 24),

          // Ambulance services
          _sectionHeader(Icons.local_hospital_rounded, 'Ambulance Services', AppTheme.dangerColor),
          const SizedBox(height: 12),

          ...ambulances.asMap().entries.map((entry) {
            final i = entry.key;
            final contact = entry.value;
            return _contactCard(
              context: context,
              name: contact['name'],
              phone: contact['phone'],
              type: 'ambulance',
              distance: contact['distance'],
              delay: i * 100,
            );
          }),

          const SizedBox(height: 24),

          // Nearby hospitals
          _sectionHeader(Icons.business_rounded, 'Nearby Hospitals', AppTheme.primaryColor),
          const SizedBox(height: 12),

          ...hospitals.asMap().entries.map((entry) {
            final i = entry.key;
            final contact = entry.value;
            return _contactCard(
              context: context,
              name: contact['name'],
              phone: contact['phone'],
              type: 'hospital',
              distance: contact['distance'],
              delay: (i + ambulances.length) * 80,
            );
          }),

          const SizedBox(height: 24),

          // Personal emergency contact
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor.withOpacity(0.12), AppTheme.secondaryColor.withOpacity(0.08)],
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
                    Icon(Icons.person_pin_circle_outlined, color: AppTheme.primaryColor, size: 18),
                    const SizedBox(width: 8),
                    Text('Personal Emergency Contact', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Priya Sharma (Family)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Text('+91 98765 43211', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _callNumber(context, '+91 98765 43211'),
                        icon: const Icon(Icons.call_outlined, size: 16),
                        label: const Text('Call'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryColor,
                          side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.message_outlined, size: 16),
                        label: const Text('SMS'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentColor,
                          side: BorderSide(color: AppTheme.accentColor.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: AppTheme.accentColor, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This feature is for genuine emergencies only. AI is NOT a substitute for emergency medical care.',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 700.ms),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      ],
    );
  }

  Widget _contactCard({
    required BuildContext context,
    required String name,
    required String phone,
    required String type,
    String? distance,
    required int delay,
  }) {
    final isAmbulance = type == 'ambulance';
    final gradient = isAmbulance ? AppTheme.dangerGradient : AppTheme.primaryGradient;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isAmbulance ? Icons.local_shipping_rounded : Icons.local_hospital_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Row(
                  children: [
                    Text(phone, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    if (distance != null) ...[
                      const SizedBox(width: 8),
                      Container(width: 3, height: 3, decoration: BoxDecoration(color: AppTheme.textMuted, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Text(distance, style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _callNumber(context, phone),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.call_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms).slideX(begin: 0.05);
  }
}
