import 'dart:typed_data';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';

class PrintService {
  Future<Uint8List> generateAdmitCardPdf(
    AdmitCardTemplate template,
    Student student,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return _buildAdmitCard(context, template, student);
        },
      ),
    );

    return await pdf.save();
  }

  Future<Uint8List> generateBulkAdmitCardPdf(
    AdmitCardTemplate template,
    List<Student> students,
  ) async {
    final pdf = pw.Document();

    for (var i = 0; i < students.length; i += 3) {
      final batch = students.sublist(i, (i + 3).clamp(0, students.length));
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          build: (pw.Context context) {
            return pw.Column(
              children: [
                for (var j = 0; j < batch.length; j++) ...[
                  if (j > 0)
                    pw.Container(
                      height: 1,
                      color: PdfColors.grey400,
                      margin: const pw.EdgeInsets.symmetric(vertical: 2),
                    ),
                  pw.Expanded(
                    child: pw.Center(
                      child: _buildCompactAdmitCard(context, template, batch[j]),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      );
    }

    return await pdf.save();
  }

  pw.Widget _buildAdmitCard(
    pw.Context context,
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      child: pw.Column(
        children: [
          pw.SizedBox(
            width: double.infinity,
            height: 140,
            child: pw.Stack(
              children: [
                if (template.logoPath != null && File(template.logoPath!).existsSync())
                  pw.Positioned.fill(
                    child: pw.Opacity(
                      opacity: 0.2,
                      child: pw.Image(
                        pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
                        fit: pw.BoxFit.contain,
                      ),
                    ),
                  ),
                pw.Center(
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      pw.Text(
                        template.schoolName,
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(template.schoolAddress, style: const pw.TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            width: double.infinity,
            color: PdfColors.grey300,
            child: pw.Center(
              child: pw.Text(
                'ADMIT CARD - ${template.examinationName} (${template.academicYear})',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('Name', student.name),
                    _infoRow('Roll No', student.rollNumber),
                    _infoRow('Class', '${student.studentClass} - ${student.section}'),
                    if (template.showDob && student.dateOfBirth != null)
                      _infoRow('DOB', student.dateOfBirth!),
                    if (template.showParentName && student.parentName != null)
                      _infoRow('Parent', student.parentName!),
                  ],
                ),
              ),
              if (template.showPhoto && student.photoPath != null && File(student.photoPath!).existsSync())
                pw.Container(
                  width: 80,
                  height: 100,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                  ),
                  child: pw.Image(
                    pw.MemoryImage(File(student.photoPath!).readAsBytesSync()),
                    fit: pw.BoxFit.cover,
                  ),
                ),
            ],
          ),
          pw.SizedBox(height: 12),
          if (template.subjects.isNotEmpty) ...[
            pw.Container(
              color: PdfColors.grey200,
              padding: const pw.EdgeInsets.all(4),
              child: pw.Row(
                children: [
                  pw.Expanded(child: pw.Text('Subject', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                  pw.Expanded(child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                  pw.Expanded(child: pw.Text('Time', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10))),
                ],
              ),
            ),
            ...template.subjects.map((s) => pw.Container(
                  padding: const pw.EdgeInsets.all(4),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(child: pw.Text(s.name, style: const pw.TextStyle(fontSize: 10))),
                      pw.Expanded(child: pw.Text(s.date, style: const pw.TextStyle(fontSize: 10))),
                      pw.Expanded(child: pw.Text(s.time, style: const pw.TextStyle(fontSize: 10))),
                    ],
                  ),
                )),
            pw.SizedBox(height: 8),
          ],
          pw.Text(
            'Instructions: ${template.instructions}',
            style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              pw.Column(
                children: [
                  pw.Text('____________________'),
                  pw.Text(template.signatureLabel1, style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Text('____________________'),
                  pw.Text(template.signatureLabel2, style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildCompactAdmitCard(
    pw.Context context,
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Transform.scale(
      scale: 0.7,
      child: _buildAdmitCard(context, template, student),
    );
  }

  pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 60,
            child: pw.Text('$label:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Future<void> printSingle(AdmitCardTemplate template, Student student) async {
    final pdfData = await generateAdmitCardPdf(template, student);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfData,
    );
  }

  Future<void> printBulk(AdmitCardTemplate template, List<Student> students) async {
    final pdfData = await generateBulkAdmitCardPdf(template, students);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfData,
    );
  }

  Future<String?> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    return file?.path;
  }
}
