import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/cases/domain/case_model.dart';

class PdfReportService {
  Future<Uint8List> generateCasePdf(CaseModel caseModel, String type) async {
    final pdf = pw.Document();

    final fontHeadline = await PdfGoogleFonts.poppinsBold();
    final fontTitle = await PdfGoogleFonts.poppinsMedium();
    final fontBody = await PdfGoogleFonts.interRegular();
    final fontBodyBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CRIMEGPT',
                      style: pw.TextStyle(
                        font: fontHeadline,
                        fontSize: 24,
                        color: PdfColor.fromHex('#0A192F'),
                      ),
                    ),
                    pw.Text(
                      'AI-POWERED LEGAL INTELLIGENCE SYSTEM',
                      style: pw.TextStyle(
                        font: fontTitle,
                        fontSize: 10,
                        color: PdfColor.fromHex('#00B4D8'),
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.red, width: 1.5),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    'CONFIDENTIAL',
                    style: pw.TextStyle(
                      font: fontHeadline,
                      fontSize: 12,
                      color: PdfColors.red,
                    ),
                  ),
                ),
              ],
            ),
            pw.Divider(thickness: 1.5, color: PdfColor.fromHex('#0A192F')),
            pw.SizedBox(height: 16),

            // Report Title
            pw.Center(
              child: pw.Text(
                type.toUpperCase(),
                style: pw.TextStyle(
                  font: fontHeadline,
                  fontSize: 18,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
            ),
            pw.SizedBox(height: 16),

            // Case Information Grid
            pw.Text('CASE META DATA', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 1),
              children: [
                pw.TableRow(
                  children: [
                    _tableCell('Case ID', caseModel.caseId, fontBodyBold, fontBody),
                    _tableCell('Incident Date', caseModel.incidentDate.toString().split(' ').first, fontBodyBold, fontBody),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _tableCell('Crime Type', caseModel.crimeType, fontBodyBold, fontBody),
                    _tableCell('Location', caseModel.location, fontBodyBold, fontBody),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _tableCell('Victim Details', caseModel.victim, fontBodyBold, fontBody),
                    _tableCell('Suspect Details', caseModel.suspect, fontBodyBold, fontBody),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _tableCell('Priority Level', caseModel.priority.displayName, fontBodyBold, fontBody),
                    _tableCell('Current Status', caseModel.status.displayName, fontBodyBold, fontBody),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),

            // Case Summary / Description
            pw.Text('INCIDENT DESCRIPTION / COMPLAINT DETAILS', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
            pw.SizedBox(height: 6),
            pw.Paragraph(
              text: caseModel.description,
              style: pw.TextStyle(font: fontBody, fontSize: 10, height: 1.4),
            ),
            pw.SizedBox(height: 20),

            // AI Analysis Section (if present)
            if (caseModel.aiAnalysis != null) ...[
              pw.Text('AI GENERATED SUMMARIZATION', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Executive Summary:',
                      style: pw.TextStyle(font: fontBodyBold, fontSize: 10),
                    ),
                    pw.Text(
                      caseModel.aiAnalysis!.executiveSummary,
                      style: pw.TextStyle(font: fontBody, fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // Key Findings
              pw.Text('KEY FINDINGS & OBSERVATIONS', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
              pw.SizedBox(height: 6),
              for (var i = 0; i < caseModel.aiAnalysis!.keyFindings.length; i++)
                pw.Bullet(
                  text: caseModel.aiAnalysis!.keyFindings[i],
                  style: pw.TextStyle(font: fontBody, fontSize: 10),
                ),
              pw.SizedBox(height: 16),

              // Legal Sections
              pw.Text('APPLICABLE IPC / BNS SECTIONS', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
              pw.SizedBox(height: 6),
              for (var i = 0; i < caseModel.aiAnalysis!.ipcBnsSections.length; i++)
                pw.Bullet(
                  text: caseModel.aiAnalysis!.ipcBnsSections[i],
                  style: pw.TextStyle(font: fontBody, fontSize: 10),
                ),
              pw.SizedBox(height: 16),

              // Investigation Recommendations
              pw.Text('TACTICAL INVESTIGATION RECOMMENDATIONS', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
              pw.SizedBox(height: 6),
              for (var i = 0; i < caseModel.aiAnalysis!.recommendations.length; i++)
                pw.Bullet(
                  text: caseModel.aiAnalysis!.recommendations[i],
                  style: pw.TextStyle(font: fontBody, fontSize: 10),
                ),
              pw.SizedBox(height: 16),

              // Chronological Timeline
              if (caseModel.aiAnalysis!.timeline.isNotEmpty) ...[
                pw.Text('CHRONOLOGICAL INCIDENT TIMELINE', style: pw.TextStyle(font: fontHeadline, fontSize: 12)),
                pw.SizedBox(height: 6),
                for (var i = 0; i < caseModel.aiAnalysis!.timeline.length; i++)
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: 120,
                        child: pw.Text(
                          caseModel.aiAnalysis!.timeline[i].date,
                          style: pw.TextStyle(font: fontBodyBold, fontSize: 9),
                        ),
                      ),
                      pw.Expanded(
                        child: pw.Text(
                          caseModel.aiAnalysis!.timeline[i].event,
                          style: pw.TextStyle(font: fontBody, fontSize: 9),
                        ),
                      ),
                    ],
                  ),
              ],
            ],

            pw.SizedBox(height: 30),
            pw.Divider(thickness: 1, color: PdfColors.grey300),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'AI Generated Suggestions. Human verification required.',
                  style: pw.TextStyle(font: fontBody, fontSize: 8, color: PdfColors.grey600),
                ),
                pw.Text(
                  'CONFIDENTIAL - LAW ENFORCEMENT USE ONLY',
                  style: pw.TextStyle(font: fontBodyBold, fontSize: 8, color: PdfColors.grey700),
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _tableCell(String label, String value, pw.Font bold, pw.Font regular) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label.toUpperCase(),
            style: pw.TextStyle(font: bold, fontSize: 8, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(font: regular, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Future<void> printReport(CaseModel caseModel, String type) async {
    final pdfBytes = await generateCasePdf(caseModel, type);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: '${caseModel.caseId}_$type.pdf',
    );
  }
}
