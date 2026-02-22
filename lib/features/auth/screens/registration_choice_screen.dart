import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/routes/app_router.dart';

class RegistrationChoiceScreen extends StatelessWidget {
  const RegistrationChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0E1A), Color(0xFF0D1B2E), Color(0xFF0A0E1A)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),

                const SizedBox(height: 30),

                Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1),

                const SizedBox(height: 8),
                Text(
                  'Join HealSense as a patient or healthcare provider',
                  style: Theme.of(context).textTheme.bodyMedium,
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 50),

                // Patient Card
                _buildRoleCard(
                  context,
                  role: 'Patient',
                  subtitle: 'Monitor your post-surgery recovery with AI-powered insights',
                  icon: Icons.person_pin_rounded,
                  gradient: AppTheme.primaryGradient,
                  features: [
                    'Daily check-in submissions',
                    'AI risk analysis',
                    'Doctor communication',
                    'Emergency contacts',
                  ],
                  onTap: () => Navigator.pushNamed(context, AppRouter.patientRegistration),
                  delay: 300,
                ),

                const SizedBox(height: 20),

                // Doctor Card
                _buildRoleCard(
                  context,
                  role: 'Doctor',
                  subtitle: 'Monitor multiple patients with intelligent analytics dashboard',
                  icon: Icons.medical_services_rounded,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  features: [
                    'Patient monitoring grid',
                    'AI analysis review',
                    'Appointment management',
                    'PDF reports',
                  ],
                  onTap: () => Navigator.pushNamed(context, AppRouter.doctorRegistration),
                  delay: 450,
                ),

                const Spacer(),

                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String role,
    required String subtitle,
    required IconData icon,
    required LinearGradient gradient,
    required List<String> features,
    required VoidCallback onTap,
    required int delay,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Register as $role',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppTheme.borderColor),
            const SizedBox(height: 12),
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(f, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                ],
              ),
            )),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.2, curve: Curves.easeOut);
  }
}
