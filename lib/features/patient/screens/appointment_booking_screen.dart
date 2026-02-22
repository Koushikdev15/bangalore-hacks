import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/gradient_button.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final PatientModel patient;

  const AppointmentBookingScreen({super.key, required this.patient});

  @override
  State<AppointmentBookingScreen> createState() => _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isBooking = false;

  final List<String> _timeSlots = [
    '9:00 AM', '9:30 AM', '10:00 AM', '10:30 AM',
    '11:00 AM', '11:30 AM', '2:00 PM', '2:30 PM',
    '3:00 PM', '3:30 PM', '4:00 PM', '4:30 PM',
  ];

  final List<DateTime> _availableDates = List.generate(14, (i) => DateTime.now().add(Duration(days: i + 1)));

  Future<void> _bookAppointment() async {
    if (_selectedDate == null || _selectedTime == null) return;

    setState(() => _isBooking = true);
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _isBooking = false);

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
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF7B2FFF), Color(0xFF00D4FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 16),
              const Text('Appointment Booked!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              Text(
                'With Dr. Kavya Reddy\n${DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate!)}\nat $_selectedTime',
                style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.notifications_active_outlined, color: AppTheme.primaryColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You\'ll receive a reminder 24 hours before your appointment.',
                        style: TextStyle(fontSize: 12, color: AppTheme.primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: 'Done',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.pop(context);
                },
                gradient: const LinearGradient(
                  colors: [Color(0xFF7B2FFF), Color(0xFF00D4FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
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
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Book Appointment',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Doctor info card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.secondaryColor.withOpacity(0.12), AppTheme.primaryColor.withOpacity(0.08)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF7B2FFF), Color(0xFFFF3B5C)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(child: Text('KR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18))),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Dr. Kavya Reddy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                  Text('Orthopedics • KMC-2024-12345', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                  Text('Apollo Hospitals, Bangalore', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.accentColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('Available', style: TextStyle(fontSize: 11, color: AppTheme.accentColor, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      const SizedBox(height: 24),

                      // Date selection
                      const Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _availableDates.length,
                          itemBuilder: (ctx, i) {
                            final date = _availableDates[i];
                            final isSelected = _selectedDate?.day == date.day;
                            final isWeekend = date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
                            return GestureDetector(
                              onTap: isWeekend ? null : () => setState(() => _selectedDate = date),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 64,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  gradient: isSelected ? AppTheme.primaryGradient : null,
                                  color: isSelected ? null : AppTheme.bgCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected ? Colors.transparent : isWeekend ? AppTheme.borderColor.withOpacity(0.3) : AppTheme.borderColor,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      DateFormat('EEE').format(date),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isSelected ? Colors.white : isWeekend ? AppTheme.textMuted.withOpacity(0.5) : AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      date.day.toString(),
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected ? Colors.white : isWeekend ? AppTheme.textMuted.withOpacity(0.5) : AppTheme.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      DateFormat('MMM').format(date),
                                      style: TextStyle(fontSize: 10, color: isSelected ? Colors.white70 : AppTheme.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 24),

                      // Time slots
                      const Text('Select Time Slot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 12),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _timeSlots.length,
                        itemBuilder: (ctx, i) {
                          final time = _timeSlots[i];
                          final isSelected = _selectedTime == time;
                          final isBooked = i == 2 || i == 5; // Mock booked slots

                          return GestureDetector(
                            onTap: isBooked ? null : () => setState(() => _selectedTime = time),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                gradient: isSelected ? AppTheme.primaryGradient : null,
                                color: isSelected ? null : isBooked ? AppTheme.bgCardLight.withOpacity(0.5) : AppTheme.bgCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? Colors.transparent : AppTheme.borderColor,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  isBooked ? 'Booked' : time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white : isBooked ? AppTheme.textMuted.withOpacity(0.4) : AppTheme.textSecondary,
                                    decoration: isBooked ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ).animate().fadeIn(delay: 300.ms),

                      const SizedBox(height: 24),

                      // Summary
                      if (_selectedDate != null && _selectedTime != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppTheme.accentColor.withOpacity(0.1), AppTheme.primaryColor.withOpacity(0.05)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event_available_rounded, color: AppTheme.accentColor, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Appointment Summary', style: TextStyle(fontSize: 12, color: AppTheme.accentColor, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate!)} at $_selectedTime',
                                      style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),

                      const SizedBox(height: 20),

                      GradientButton(
                        text: 'Confirm Appointment',
                        onPressed: (_selectedDate != null && _selectedTime != null) ? _bookAppointment : null,
                        isLoading: _isBooking,
                        icon: Icons.check_circle_outline_rounded,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7B2FFF), Color(0xFF00D4FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ).animate().fadeIn(delay: 400.ms),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
