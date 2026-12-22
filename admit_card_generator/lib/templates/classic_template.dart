import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/admit_card_template.dart';
import '../models/student.dart';

const _classicPrimary = Color(0xFF123B6A);
const _classicAccent = Color(0xFFC28A2E);
const _classicPaper = Color(0xFFF8FBFF);

class ClassicPreview extends StatelessWidget {
  final AdmitCardTemplate template;
  final Student student;

  const ClassicPreview(this.template, this.student, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _classicPrimary.withValues(alpha: 0.15),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: _classicPrimary.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_classicPaper, Colors.white],
                  ),
                ),
              ),
            ),
            if (_hasLogo(template.logoPath))
              Positioned(
                right: 24,
                top: 118,
                bottom: 86,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.06,
                    child: Image.file(
                      File(template.logoPath!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 8, child: _buildIdentityPanel()),
                      const SizedBox(width: 14),
                      Expanded(flex: 5, child: _buildExamPanel()),
                    ],
                  ),
                  if (template.subjects.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildSubjectsPanel(),
                  ],
                  if (template.instructions.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildInstructionsPanel(),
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_classicPrimary, Color(0xFF0A2443)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _buildLogoBadge(size: 70),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _safeValue(template.schoolName, fallback: 'School Name'),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _safeValue(
                    template.schoolAddress,
                    fallback: 'School address',
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.white70,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _headerTag('Admit Card'),
                    _headerTag(
                      _safeValue(
                        template.examinationName,
                        fallback: 'Examination',
                      ),
                    ),
                    _headerTag(
                      _safeValue(
                        template.academicYear,
                        fallback: 'Academic Year',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _classicPrimary.withValues(alpha: 0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                _detailRow('Student Name', student.name),
                _detailRow('Roll Number', student.rollNumber),
                _detailRow('Registration No', student.registrationNumber),
                _detailRow(
                  'Class & Section',
                  '${student.studentClass} - ${student.section}',
                ),
                if (template.showDob)
                  _detailRow(
                    'Date of Birth',
                    _safeValue(student.dateOfBirth, fallback: 'Not provided'),
                  ),
                if (template.showParentName)
                  _detailRow(
                    'Parent / Guardian',
                    _safeValue(student.parentName, fallback: 'Not provided'),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _buildPhotoPanel(),
        ],
      ),
    );
  }

  Widget _buildExamPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2EA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _classicAccent.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exam Summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _classicPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _summaryTile(
            'Exam',
            _safeValue(template.examinationName, fallback: 'Not set'),
          ),
          const SizedBox(height: 10),
          _summaryTile(
            'Center',
            _safeValue(template.examCenter, fallback: 'School Campus'),
          ),
          const SizedBox(height: 10),
          _summaryTile(
            'Academic Year',
            _safeValue(template.academicYear, fallback: 'Current session'),
          ),
          const SizedBox(height: 10),
          _summaryTile('Subjects', '${template.subjects.length} scheduled'),
        ],
      ),
    );
  }

  Widget _buildSubjectsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _classicPrimary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subject Schedule',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _classicPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _classicPrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Subject',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: _classicPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Date',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: _classicPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Time',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: _classicPrimary,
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFCFDFE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _classicPrimary.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      subject.name,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      subject.date,
                      style: const TextStyle(fontSize: 10.2),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      subject.time,
                      style: const TextStyle(fontSize: 10.2),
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

  Widget _buildInstructionsPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _classicAccent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _classicAccent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: _classicPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              template.instructions,
              style: const TextStyle(
                fontSize: 10.2,
                height: 1.45,
                color: Color(0xFF3E4B5D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Expanded(child: _signatureBlock(template.signatureLabel1)),
        const SizedBox(width: 24),
        Expanded(child: _signatureBlock(template.signatureLabel2)),
      ],
    );
  }

  Widget _buildLogoBadge({double size = 64}) {
    final hasLogo = _hasLogo(template.logoPath);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasLogo
          ? Padding(
              padding: const EdgeInsets.all(10),
              child: Image.file(File(template.logoPath!), fit: BoxFit.contain),
            )
          : const Icon(Icons.apartment_rounded, color: Colors.white, size: 28),
    );
  }

  Widget _buildPhotoPanel() {
    final hasPhoto = template.showPhoto && _hasPhoto(student.photoPath);
    return Container(
      width: 118,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _classicPrimary.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Container(
            width: 94,
            height: 112,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _classicPrimary.withValues(alpha: 0.12),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasPhoto
                ? Image.file(File(student.photoPath!), fit: BoxFit.cover)
                : const Icon(
                    Icons.person_rounded,
                    size: 34,
                    color: Color(0xFF94A3B8),
                  ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verified Photo',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: _classicPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FBFE),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _classicPrimary.withValues(alpha: 0.08)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 108,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5F6F84),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF102A43),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _classicAccent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              color: Color(0xFF85623A),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _classicPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _headerTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _signatureBlock(String label) {
    return Column(
      children: [
        Container(height: 1.2, color: _classicPrimary.withValues(alpha: 0.3)),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: _classicPrimary,
          ),
        ),
      ],
    );
  }
}

class ClassicPdfBuilder {
  static pw.Widget build(
    pw.Context context,
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(18),
        border: pw.Border.all(
          color: const PdfColor(0.83, 0.88, 0.94),
          width: 1.2,
        ),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 18,
        verticalRadius: 18,
        child: pw.Stack(
          children: [
            pw.Positioned.fill(
              child: pw.Container(
                decoration: const pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [PdfColor(0.972, 0.984, 1), PdfColors.white],
                    begin: pw.Alignment.topCenter,
                    end: pw.Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            if (_hasLogo(template.logoPath))
              pw.Positioned(
                right: 20,
                top: 110,
                bottom: 84,
                child: pw.Opacity(
                  opacity: 0.05,
                  child: pw.Image(
                    pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
                    fit: pw.BoxFit.contain,
                  ),
                ),
              ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(18),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildPdfHeader(template),
                  pw.SizedBox(height: 14),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        flex: 8,
                        child: _buildPdfIdentityPanel(template, student),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(flex: 5, child: _buildPdfExamPanel(template)),
                    ],
                  ),
                  if (template.subjects.isNotEmpty) ...[
                    pw.SizedBox(height: 14),
                    _buildPdfSubjectsPanel(template),
                  ],
                  if (template.instructions.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 14),
                    _buildPdfInstructionsPanel(template),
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
    return pw.Container(
      padding: const pw.EdgeInsets.all(18),
      decoration: const pw.BoxDecoration(
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(16)),
        gradient: pw.LinearGradient(
          colors: [
            PdfColor(0.071, 0.231, 0.416),
            PdfColor(0.039, 0.141, 0.263),
          ],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
      ),
      child: pw.Row(
        children: [
          _buildPdfLogoBadge(template, 62),
          pw.SizedBox(width: 14),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _safeValue(template.schoolName, fallback: 'School Name'),
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  _safeValue(
                    template.schoolAddress,
                    fallback: 'School address',
                  ),
                  style: const pw.TextStyle(
                    fontSize: 10.5,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _pdfHeaderTag('Admit Card'),
                    _pdfHeaderTag(
                      _safeValue(
                        template.examinationName,
                        fallback: 'Examination',
                      ),
                    ),
                    _pdfHeaderTag(
                      _safeValue(
                        template.academicYear,
                        fallback: 'Academic Year',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfIdentityPanel(
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.87, 0.91, 0.95)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              children: [
                _pdfDetailRow('Student Name', student.name),
                _pdfDetailRow('Roll Number', student.rollNumber),
                _pdfDetailRow('Registration No', student.registrationNumber),
                _pdfDetailRow(
                  'Class & Section',
                  '${student.studentClass} - ${student.section}',
                ),
                if (template.showDob)
                  _pdfDetailRow(
                    'Date of Birth',
                    _safeValue(student.dateOfBirth, fallback: 'Not provided'),
                  ),
                if (template.showParentName)
                  _pdfDetailRow(
                    'Parent / Guardian',
                    _safeValue(student.parentName, fallback: 'Not provided'),
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 14),
          _buildPdfPhotoPanel(template, student),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfExamPanel(AdmitCardTemplate template) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.969, 0.949, 0.918),
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.93, 0.84, 0.72)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Exam Summary',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.071, 0.231, 0.416),
            ),
          ),
          pw.SizedBox(height: 12),
          _pdfSummaryTile(
            'Exam',
            _safeValue(template.examinationName, fallback: 'Not set'),
          ),
          pw.SizedBox(height: 8),
          _pdfSummaryTile(
            'Center',
            _safeValue(template.examCenter, fallback: 'School Campus'),
          ),
          pw.SizedBox(height: 8),
          _pdfSummaryTile(
            'Academic Year',
            _safeValue(template.academicYear, fallback: 'Current session'),
          ),
          pw.SizedBox(height: 8),
          _pdfSummaryTile('Subjects', '${template.subjects.length} scheduled'),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfSubjectsPanel(AdmitCardTemplate template) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.87, 0.91, 0.95)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Subject Schedule',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.071, 0.231, 0.416),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: pw.BoxDecoration(
              color: const PdfColor(0.93, 0.96, 1),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(flex: 5, child: _pdfTableHeader('Subject')),
                pw.Expanded(flex: 3, child: _pdfTableHeader('Date')),
                pw.Expanded(flex: 2, child: _pdfTableHeader('Time')),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          ...template.subjects.map(
            (subject) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 7),
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 9,
              ),
              decoration: pw.BoxDecoration(
                color: const PdfColor(0.988, 0.992, 0.996),
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: const PdfColor(0.9, 0.93, 0.96)),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    flex: 5,
                    child: pw.Text(
                      subject.name,
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      subject.date,
                      style: const pw.TextStyle(fontSize: 9.8),
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      subject.time,
                      style: const pw.TextStyle(fontSize: 9.8),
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

  static pw.Widget _buildPdfInstructionsPanel(AdmitCardTemplate template) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor(1, 0.973, 0.933),
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.95, 0.85, 0.72)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 24,
            height: 24,
            decoration: pw.BoxDecoration(
              color: const PdfColor(0.95, 0.89, 0.79),
              borderRadius: pw.BorderRadius.circular(7),
            ),
            child: pw.Center(
              child: pw.Text(
                'i',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.071, 0.231, 0.416),
                ),
              ),
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Text(
              template.instructions,
              style: const pw.TextStyle(
                fontSize: 9.5,
                lineSpacing: 2,
                color: PdfColor(0.243, 0.294, 0.365),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfFooter(AdmitCardTemplate template) {
    return pw.Row(
      children: [
        pw.Expanded(child: _pdfSignatureBlock(template.signatureLabel1)),
        pw.SizedBox(width: 20),
        pw.Expanded(child: _pdfSignatureBlock(template.signatureLabel2)),
      ],
    );
  }

  static pw.Widget _buildPdfLogoBadge(AdmitCardTemplate template, double size) {
    final hasLogo = _hasLogo(template.logoPath);
    return pw.Container(
      width: size,
      height: size,
      decoration: pw.BoxDecoration(
        color: const PdfColor(1, 1, 1, 0.12),
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(1, 1, 1, 0.16)),
      ),
      padding: const pw.EdgeInsets.all(10),
      child: hasLogo
          ? pw.Image(
              pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
              fit: pw.BoxFit.contain,
            )
          : pw.Center(
              child: pw.Text(
                'LOGO',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
    );
  }

  static pw.Widget _buildPdfPhotoPanel(
    AdmitCardTemplate template,
    Student student,
  ) {
    final hasPhoto = template.showPhoto && _hasPhoto(student.photoPath);
    return pw.Container(
      width: 108,
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.972, 0.98, 0.988),
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.88, 0.91, 0.95)),
      ),
      child: pw.Column(
        children: [
          pw.Container(
            width: 86,
            height: 104,
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: const PdfColor(0.88, 0.91, 0.95)),
            ),
            child: pw.ClipRRect(
              horizontalRadius: 12,
              verticalRadius: 12,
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
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ),
            ),
          ),
          pw.SizedBox(height: 7),
          pw.Text(
            'Verified Photo',
            style: pw.TextStyle(
              fontSize: 8.8,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.071, 0.231, 0.416),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: pw.BoxDecoration(
          color: const PdfColor(0.976, 0.984, 0.996),
          borderRadius: pw.BorderRadius.circular(12),
          border: pw.Border.all(color: const PdfColor(0.91, 0.94, 0.97)),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 96,
              child: pw.Text(
                label,
                style: pw.TextStyle(
                  fontSize: 9.2,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.373, 0.435, 0.518),
                ),
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Expanded(
              child: pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.063, 0.165, 0.263),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _pdfSummaryTile(String label, String value) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: const PdfColor(0.95, 0.87, 0.77)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 8.8,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.522, 0.384, 0.227),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.071, 0.231, 0.416),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfTableHeader(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 9.5,
        fontWeight: pw.FontWeight.bold,
        color: const PdfColor(0.071, 0.231, 0.416),
      ),
    );
  }

  static pw.Widget _pdfHeaderTag(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: pw.BoxDecoration(
        color: const PdfColor(1, 1, 1, 0.12),
        borderRadius: pw.BorderRadius.circular(30),
        border: pw.Border.all(color: const PdfColor(1, 1, 1, 0.15)),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.8,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    );
  }

  static pw.Widget _pdfSignatureBlock(String label) {
    return pw.Column(
      children: [
        pw.Container(height: 1, color: const PdfColor(0.55, 0.65, 0.75)),
        pw.SizedBox(height: 8),
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor(0.071, 0.231, 0.416),
          ),
        ),
      ],
    );
  }
}

bool _hasLogo(String? path) => path != null && File(path).existsSync();

bool _hasPhoto(String? path) => path != null && File(path).existsSync();

String _safeValue(String? value, {required String fallback}) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}
