import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/admit_card_template.dart';
import '../models/student.dart';

const _minimalInk = Color(0xFF223042);
const _minimalMuted = Color(0xFF66758A);
const _minimalLine = Color(0xFFD7E0EA);

class MinimalPreview extends StatelessWidget {
  final AdmitCardTemplate template;
  final Student student;

  const MinimalPreview(this.template, this.student, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _minimalLine),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            if (_assetExists(template.logoPath))
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Opacity(
                      opacity: 0.045,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 24),
                        child: Image.file(
                          File(template.logoPath!),
                          width: 180,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildIdentityBlock()),
                      const SizedBox(width: 14),
                      Expanded(flex: 4, child: _buildQuickFacts()),
                    ],
                  ),
                  if (template.subjects.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildSubjects(),
                  ],
                  if (template.instructions.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildInstructions(),
                  ],
                  const SizedBox(height: 18),
                  _buildFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLogoTile(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _safeText(template.schoolName, 'School Name').toUpperCase(),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _minimalInk,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _safeText(template.schoolAddress, 'School address'),
                style: const TextStyle(
                  fontSize: 10.8,
                  color: _minimalMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _tag('Admit Card'),
                  _tag(_safeText(template.examinationName, 'Examination')),
                  _tag(_safeText(template.academicYear, 'Academic Year')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityBlock() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _minimalLine),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _row('Student Name', student.name),
                    _row('Roll Number', student.rollNumber),
                    _row('Registration No', student.registrationNumber),
                    _row(
                      'Class & Section',
                      '${student.studentClass} - ${student.section}',
                    ),
                    if (template.showDob)
                      _row(
                        'Date of Birth',
                        _safeText(student.dateOfBirth, 'Not provided'),
                      ),
                    if (template.showParentName)
                      _row(
                        'Parent / Guardian',
                        _safeText(student.parentName, 'Not provided'),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _buildPhotoTile(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFacts() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFFAFCFF),
        border: Border.all(color: _minimalLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exam Details',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _minimalInk,
            ),
          ),
          const SizedBox(height: 12),
          _fact('Exam', _safeText(template.examinationName, 'Not set')),
          _fact('Center', _safeText(template.examCenter, 'School Campus')),
          _fact('Year', _safeText(template.academicYear, 'Current')),
          _fact('Subjects', '${template.subjects.length} papers'),
        ],
      ),
    );
  }

  Widget _buildSubjects() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _minimalLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Schedule',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _minimalInk,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      fontSize: 10.2,
                      fontWeight: FontWeight.w700,
                      color: _minimalInk,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Date',
                    style: TextStyle(
                      fontSize: 10.2,
                      fontWeight: FontWeight.w700,
                      color: _minimalInk,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Time',
                    style: TextStyle(
                      fontSize: 10.2,
                      fontWeight: FontWeight.w700,
                      color: _minimalInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...template.subjects.map(
            (subject) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _minimalLine.withValues(alpha: 0.8)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      subject.name,
                      style: const TextStyle(
                        fontSize: 10.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      subject.date,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      subject.time,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFFF8FAFD),
        border: Border.all(color: _minimalLine),
      ),
      child: Text(
        template.instructions,
        style: const TextStyle(fontSize: 10, color: _minimalMuted, height: 1.5),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Expanded(child: _signature(template.signatureLabel1)),
        const SizedBox(width: 22),
        Expanded(child: _signature(template.signatureLabel2)),
      ],
    );
  }

  Widget _buildLogoTile() {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _minimalLine),
        color: const Color(0xFFF7FAFD),
      ),
      clipBehavior: Clip.antiAlias,
      child: _assetExists(template.logoPath)
          ? Padding(
              padding: const EdgeInsets.all(10),
              child: Image.file(File(template.logoPath!), fit: BoxFit.contain),
            )
          : const Icon(
              Icons.account_balance_rounded,
              color: _minimalMuted,
              size: 26,
            ),
    );
  }

  Widget _buildPhotoTile() {
    final hasPhoto = template.showPhoto && _assetExists(student.photoPath);
    return Container(
      width: 112,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _minimalLine),
        color: const Color(0xFFF7FAFD),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 108,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              border: Border.all(color: _minimalLine),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasPhoto
                ? Image.file(File(student.photoPath!), fit: BoxFit.cover)
                : const Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: _minimalMuted,
                  ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Photo ID',
            style: TextStyle(
              fontSize: 9.2,
              fontWeight: FontWeight.w700,
              color: _minimalInk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.8,
                color: _minimalMuted,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 10.5,
                color: _minimalInk,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fact(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.4,
              color: _minimalMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10.6,
              color: _minimalInk,
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: const Color(0xFFF4F7FB),
        border: Border.all(color: _minimalLine),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 9.6,
          fontWeight: FontWeight.w700,
          color: _minimalInk,
        ),
      ),
    );
  }

  Widget _signature(String label) {
    return Column(
      children: [
        Container(height: 1, color: _minimalLine),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.8,
            fontWeight: FontWeight.w700,
            color: _minimalInk,
          ),
        ),
      ],
    );
  }
}

class MinimalPdfBuilder {
  static pw.Widget build(
    pw.Context context,
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 16,
        verticalRadius: 16,
        child: pw.Stack(
          children: [
            if (_assetExists(template.logoPath))
              pw.Positioned.fill(
                child: pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Opacity(
                    opacity: 0.04,
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.only(right: 24),
                      child: pw.Image(
                        pw.MemoryImage(
                          File(template.logoPath!).readAsBytesSync(),
                        ),
                        width: 160,
                        fit: pw.BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(18),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildPdfHeader(template),
                  pw.SizedBox(height: 16),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        flex: 7,
                        child: _buildPdfIdentityBlock(template, student),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        flex: 4,
                        child: _buildPdfQuickFacts(template),
                      ),
                    ],
                  ),
                  if (template.subjects.isNotEmpty) ...[
                    pw.SizedBox(height: 14),
                    _buildPdfSubjects(template),
                  ],
                  if (template.instructions.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 14),
                    _buildPdfInstructions(template),
                  ],
                  pw.SizedBox(height: 18),
                  _buildPdfFooter(template),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildPdfHeader(AdmitCardTemplate template) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildPdfLogoTile(template),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                _safeText(template.schoolName, 'School Name').toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 16.5,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.137, 0.188, 0.259),
                  letterSpacing: 0.4,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                _safeText(template.schoolAddress, 'School address'),
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColor(0.4, 0.459, 0.541),
                ),
              ),
              pw.SizedBox(height: 9),
              pw.Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  _pdfTag('Admit Card'),
                  _pdfTag(_safeText(template.examinationName, 'Examination')),
                  _pdfTag(_safeText(template.academicYear, 'Academic Year')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPdfIdentityBlock(
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
        color: PdfColors.white,
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              children: [
                _pdfRow('Student Name', student.name),
                _pdfRow('Roll Number', student.rollNumber),
                _pdfRow('Registration No', student.registrationNumber),
                _pdfRow(
                  'Class & Section',
                  '${student.studentClass} - ${student.section}',
                ),
                if (template.showDob)
                  _pdfRow(
                    'Date of Birth',
                    _safeText(student.dateOfBirth, 'Not provided'),
                  ),
                if (template.showParentName)
                  _pdfRow(
                    'Parent / Guardian',
                    _safeText(student.parentName, 'Not provided'),
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          _buildPdfPhotoTile(template, student),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfQuickFacts(AdmitCardTemplate template) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(14),
        color: const PdfColor(0.98, 0.988, 0.996),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Exam Details',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.137, 0.188, 0.259),
            ),
          ),
          pw.SizedBox(height: 12),
          _pdfFact('Exam', _safeText(template.examinationName, 'Not set')),
          _pdfFact('Center', _safeText(template.examCenter, 'School Campus')),
          _pdfFact('Year', _safeText(template.academicYear, 'Current')),
          _pdfFact('Subjects', '${template.subjects.length} papers'),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfSubjects(AdmitCardTemplate template) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Schedule',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.137, 0.188, 0.259),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: pw.BoxDecoration(
              color: const PdfColor(0.957, 0.969, 0.984),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(flex: 5, child: _pdfHeader('Subject')),
                pw.Expanded(flex: 3, child: _pdfHeader('Date')),
                pw.Expanded(flex: 2, child: _pdfHeader('Time')),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          ...template.subjects.map(
            (subject) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: const PdfColor(0.87, 0.9, 0.94)),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    flex: 5,
                    child: pw.Text(
                      subject.name,
                      style: pw.TextStyle(
                        fontSize: 9.8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      subject.date,
                      style: const pw.TextStyle(fontSize: 9.6),
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      subject.time,
                      style: const pw.TextStyle(fontSize: 9.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfInstructions(AdmitCardTemplate template) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(12),
        color: const PdfColor(0.973, 0.98, 0.992),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
      ),
      child: pw.Text(
        template.instructions,
        style: const pw.TextStyle(
          fontSize: 9.4,
          color: PdfColor(0.4, 0.459, 0.541),
          lineSpacing: 2,
        ),
      ),
    );
  }

  static pw.Widget _buildPdfFooter(AdmitCardTemplate template) {
    return pw.Row(
      children: [
        pw.Expanded(child: _pdfSignature(template.signatureLabel1)),
        pw.SizedBox(width: 22),
        pw.Expanded(child: _pdfSignature(template.signatureLabel2)),
      ],
    );
  }

  static pw.Widget _buildPdfLogoTile(AdmitCardTemplate template) {
    return pw.Container(
      width: 58,
      height: 58,
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
        color: const PdfColor(0.973, 0.98, 0.992),
      ),
      padding: const pw.EdgeInsets.all(10),
      child: _assetExists(template.logoPath)
          ? pw.Image(
              pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
              fit: pw.BoxFit.contain,
            )
          : pw.Center(
              child: pw.Text(
                'LOGO',
                style: pw.TextStyle(
                  fontSize: 9.2,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
              ),
            ),
    );
  }

  static pw.Widget _buildPdfPhotoTile(
    AdmitCardTemplate template,
    Student student,
  ) {
    final hasPhoto = template.showPhoto && _assetExists(student.photoPath);
    return pw.Container(
      width: 104,
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
        color: const PdfColor(0.973, 0.98, 0.992),
      ),
      child: pw.Column(
        children: [
          pw.Container(
            width: 82,
            height: 102,
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(10),
              color: PdfColors.white,
              border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
            ),
            child: pw.ClipRRect(
              horizontalRadius: 10,
              verticalRadius: 10,
              child: hasPhoto
                  ? pw.Image(
                      pw.MemoryImage(
                        File(student.photoPath!).readAsBytesSync(),
                      ),
                      fit: pw.BoxFit.cover,
                    )
                  : pw.Center(
                      child: pw.Text(
                        'PHOTO',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ),
            ),
          ),
          pw.SizedBox(height: 7),
          pw.Text(
            'Photo ID',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.137, 0.188, 0.259),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 96,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor(0.4, 0.459, 0.541),
              ),
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9.8,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor(0.137, 0.188, 0.259),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfFact(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 9),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 8.8,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.4, 0.459, 0.541),
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 9.8,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.137, 0.188, 0.259),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfTag(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(999),
        color: const PdfColor(0.957, 0.969, 0.984),
        border: pw.Border.all(color: const PdfColor(0.843, 0.878, 0.918)),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.8,
          fontWeight: pw.FontWeight.bold,
          color: const PdfColor(0.137, 0.188, 0.259),
        ),
      ),
    );
  }

  static pw.Widget _pdfHeader(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 9.2,
        fontWeight: pw.FontWeight.bold,
        color: const PdfColor(0.137, 0.188, 0.259),
      ),
    );
  }

  static pw.Widget _pdfSignature(String label) {
    return pw.Column(
      children: [
        pw.Container(height: 1, color: const PdfColor(0.843, 0.878, 0.918)),
        pw.SizedBox(height: 8),
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9.2,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor(0.137, 0.188, 0.259),
          ),
        ),
      ],
    );
  }
}

bool _assetExists(String? path) => path != null && File(path).existsSync();

String _safeText(String? value, String fallback) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}
