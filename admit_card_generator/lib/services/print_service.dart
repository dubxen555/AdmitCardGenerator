import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:image_picker/image_picker.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';
import '../templates/template_base.dart';

class PrintService {
  Future<Uint8List> generateAdmitCardPdf(
    AdmitCardTemplate template,
    Student student,
  ) async {
    final pdf = pw.Document();
    final builder = getTemplateById(template.templateType);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return builder.buildPdf(context, template, student);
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
    final builder = getTemplateById(template.templateType);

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
                      child: pw.Transform.scale(
                        scale: 0.7,
                        child: builder.buildPdf(context, template, batch[j]),
                      ),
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
