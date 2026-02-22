import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class PatientRegistrationScreen extends StatefulWidget {
  const PatientRegistrationScreen({super.key});

  @override
  State<PatientRegistrationScreen> createState() => _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _doctorIdController = TextEditingController();
  final _medicalRecordController = TextEditingController();
  final _surgeryTypeController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  String _selectedGender = 'Male';
  bool _isLoading = false;
  bool _obscurePassword = true;
  int _currentStep = 0;

  late AuthService _authService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _authService = Provider.of<AuthService>(context);
  }

  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _surgeryTypes = [
    'Total Knee Arthroplasty',
    'Total Hip Arthroplasty',
    'Lumbar Fusion',
    'Coronary Bypass',
    'Laparoscopic Surgery',
    'Appendectomy',
    'Cardiac Surgery',
    'Orthopedic Surgery',
    'Other',
  ];
  String _selectedSurgeryType = 'Total Knee Arthroplasty';

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _authService.registerPatient(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      gender: _selectedGender,
      doctorId: _doctorIdController.text.trim(),
      medicalRecordName: _medicalRecordController.text.trim(),
      surgeryType: _selectedSurgeryType,
      emergencyContactName: _emergencyNameController.text.trim(),
      emergencyContactPhone: _emergencyPhoneController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _buildSuccessDialog(ctx),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? 'Registration failed'),
          backgroundColor: AppTheme.dangerColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSuccessDialog(BuildContext ctx) {
    return Dialog(
      backgroundColor: AppTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.successGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 20),
            Text(
              'Registration Successful!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your patient account has been created. You can now sign in with your credentials.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Sign In Now',
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.pushReplacementNamed(context, AppRouter.login);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _doctorIdController.dispose();
    _medicalRecordController.dispose();
    _surgeryTypeController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Patient Registration',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            'Step ${_currentStep + 1} of 3',
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_currentStep + 1) / 3,
                    backgroundColor: AppTheme.bgCardLight,
                    valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                    minHeight: 4,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        if (_currentStep == 0) ..._buildStep1(),
                        if (_currentStep == 1) ..._buildStep2(),
                        if (_currentStep == 2) ..._buildStep3(),

                        const SizedBox(height: 24),

                        Row(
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
                                text: _currentStep < 2 ? 'Next Step' : 'Create Account',
                                onPressed: () {
                                  if (_currentStep < 2) {
                                    setState(() => _currentStep++);
                                  } else {
                                    _handleRegister();
                                  }
                                },
                                isLoading: _isLoading,
                                icon: _currentStep < 2 ? Icons.arrow_forward_rounded : Icons.check_rounded,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildStep1() {
    return [
      _sectionHeader('Personal Information', Icons.person_outline_rounded),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: _firstNameController,
              label: 'First Name',
              hint: 'First name',
              icon: Icons.badge_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomTextField(
              controller: _lastNameController,
              label: 'Last Name',
              hint: 'Last name',
              icon: Icons.badge_outlined,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _emailController,
        label: 'Email Address',
        hint: 'your.email@example.com',
        icon: Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
        validator: (v) {
          if (v!.isEmpty) return 'Required';
          if (!v.contains('@')) return 'Invalid email';
          return null;
        },
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _passwordController,
        label: 'Password',
        hint: 'Create a strong password',
        icon: Icons.lock_outline_rounded,
        obscureText: _obscurePassword,
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: AppTheme.textSecondary,
            size: 20,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        validator: (v) {
          if (v!.isEmpty) return 'Required';
          if (v.length < 6) return 'Min 6 characters';
          return null;
        },
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _phoneController,
        label: 'Phone Number',
        hint: '+91 98765 43210',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      const SizedBox(height: 16),
      // Gender selector
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.bgCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: DropdownButtonFormField<String>(
          value: _selectedGender,
          dropdownColor: AppTheme.bgCard,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
          decoration: const InputDecoration(
            labelText: 'Gender',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (v) => setState(() => _selectedGender = v!),
        ),
      ),
    ].map<Widget>((w) => w is SizedBox ? w : w.animate().fadeIn(duration: 400.ms).slideY(begin: 0.1)).toList();
  }

  List<Widget> _buildStep2() {
    return [
      _sectionHeader('Medical Information', Icons.medical_information_outlined),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _medicalRecordController,
        label: 'Medical Record Name',
        hint: 'e.g. Knee Replacement Surgery',
        icon: Icons.folder_outlined,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.bgCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: DropdownButtonFormField<String>(
          value: _selectedSurgeryType,
          dropdownColor: AppTheme.bgCard,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
          decoration: const InputDecoration(
            labelText: 'Surgery Type',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          items: _surgeryTypes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSurgeryType = v!),
        ),
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _doctorIdController,
        label: 'Assigned Doctor ID',
        hint: 'Enter your doctor\'s ID',
        icon: Icons.local_hospital_outlined,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.warningColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.warningColor, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Ask your doctor for their HealSense Doctor ID to link your account',
                style: TextStyle(fontSize: 12, color: AppTheme.warningColor),
              ),
            ),
          ],
        ),
      ),
    ].map<Widget>((w) => w is SizedBox ? w : w.animate().fadeIn(duration: 400.ms).slideY(begin: 0.1)).toList();
  }

  List<Widget> _buildStep3() {
    return [
      _sectionHeader('Emergency Contact', Icons.emergency_outlined),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _emergencyNameController,
        label: 'Emergency Contact Name',
        hint: 'Full name',
        icon: Icons.contact_emergency_outlined,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      const SizedBox(height: 16),
      CustomTextField(
        controller: _emergencyPhoneController,
        label: 'Emergency Contact Phone',
        hint: '+91 98765 43210',
        icon: Icons.phone_in_talk_outlined,
        keyboardType: TextInputType.phone,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      const SizedBox(height: 24),
      // Summary card
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryColor.withOpacity(0.1), AppTheme.secondaryColor.withOpacity(0.1)],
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
                Text('Registration Summary', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            _summaryRow('Name', '${_firstNameController.text} ${_lastNameController.text}'),
            _summaryRow('Email', _emailController.text),
            _summaryRow('Surgery', _selectedSurgeryType),
            _summaryRow('Doctor ID', _doctorIdController.text),
          ],
        ),
      ),
    ].map<Widget>((w) => w is SizedBox ? w : w.animate().fadeIn(duration: 400.ms).slideY(begin: 0.1)).toList();
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}
