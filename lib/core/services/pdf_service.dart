import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<void> generatePatientReport(PatientModel patient, List<DailyCheckIn> checkins) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('h:mm a');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('HealSense - Clinical Recovery Report', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                pw.Text(dateFormat.format(DateTime.now())),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          
          // Patient Info Section
          pw.Header(level: 1, text: 'Patient Information'),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Full Name', '${patient.firstName} ${patient.lastName}'),
              _buildInfoRow('Email', patient.email),
              _buildInfoRow('Surgery Type', patient.surgeryType),
              _buildInfoRow('Medical Record', patient.medicalRecordName),
              _buildInfoRow('Current Risk Level', patient.riskLevel.toUpperCase()),
              _buildInfoRow('Latest Risk Score', '${patient.latestRiskScore?.toStringAsFixed(1) ?? 'N/A'}/100'),
            ],
          ),
          pw.SizedBox(height: 20),

          // Recovery Summary
          pw.Header(level: 1, text: 'Check-In History Summary'),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headers: ['Date', 'Pain', 'Mobility', 'Swelling', 'Risk'],
            data: checkins.take(10).map((c) => [
              dateFormat.format(c.submittedAt),
              '${c.painLevel}/10',
              c.mobilityStatus,
              c.swelling ? 'Yes' : 'No',
              '${c.riskScore}%'
            ]).toList(),
          ),
          
          pw.SizedBox(height: 20),
          
          // Latest Detailed Check-In
          if (checkins.isNotEmpty) ...[
            pw.Header(level: 1, text: 'Latest Check-In Details (${dateFormat.format(checkins.first.submittedAt)})'),
            pw.Bullet(text: 'Vomiting: ${checkins.first.vomiting ? 'Yes' : 'No'}'),
            pw.Bullet(text: 'Fever/Chills: ${checkins.first.feverChills ? 'Yes' : 'No'}'),
            pw.Bullet(text: 'Sleep: ${checkins.first.sleepHours} hours'),
            pw.Bullet(text: 'Appetite: ${checkins.first.appetiteLevel}'),
            pw.Bullet(text: 'Medication Taken: ${checkins.first.takingMedication ? 'Yes' : 'No'}'),
            if (checkins.first.patientQueries.isNotEmpty)
              pw.Paragraph(text: 'Patient Query: ${checkins.first.patientQueries}', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
          ],
          
          pw.Footer(
            padding: const pw.EdgeInsets.only(top: 20),
            trailing: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}'),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 120, child: pw.Text('$label:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Text(value),
        ],
      ),
    );
  }
}
