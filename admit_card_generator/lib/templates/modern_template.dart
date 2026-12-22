import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/admit_card_template.dart';
import '../models/student.dart';

const _accentColor = Color(0xFF1565C0);
const _lightAccent = Color(0xFFE3F2FD);
const _modernDeep = Color(0xFF0F2742);
const _modernSlate = Color(0xFF4A5D75);

class ModernPreview extends StatelessWidget {
  final AdmitCardTemplate template;
  final Student student;

  const ModernPreview(this.template, this.student, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _modernDeep.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
        border: Border.all(color: _accentColor.withValues(alpha: 0.14)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      _lightAccent.withValues(alpha: 0.55),
                      Colors.white,
                    ],
                  ),
                ),
              ),
            ),
            if (_hasAsset(template.logoPath))
              Positioned(
                right: 18,
                top: 88,
                bottom: 110,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.05,
                    child: Image.file(
                      File(template.logoPath!),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 8, child: _buildProfilePanel()),
                          const SizedBox(width: 14),
                          Expanded(flex: 5, child: _buildMetaRail()),
                        ],
                      ),
                      if (template.subjects.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildSchedulePanel(),
                      ],
                      if (template.instructions.trim().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildInstructionBand(),
                      ],
                      const SizedBox(height: 18),
                      _buildFooter(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_modernDeep, _accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildLogoBadge(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _safe(template.schoolName, 'School Name'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _safe(template.schoolAddress, 'School address'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Academic Year',
                      style: TextStyle(fontSize: 9.5, color: Colors.white70),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _safe(template.academicYear, 'Current session'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _headerChip('Admit Card'),
              _headerChip(_safe(template.examinationName, 'Examination')),
              _headerChip(_safe(template.examCenter, 'Exam Center')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhotoPanel(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _modernDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Roll ${student.rollNumber}  •  ${student.studentClass}-${student.section}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _modernSlate,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _miniChip('Reg ${student.registrationNumber}'),
                        if (template.showDob)
                          _miniChip(
                            'DOB ${_safe(student.dateOfBirth, 'Not provided')}',
                          ),
                        if (template.showParentName)
                          _miniChip(
                            _safe(student.parentName, 'Guardian not set'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _factCard('Candidate ID', student.registrationNumber),
              ),
              const SizedBox(width: 10),
              Expanded(child: _factCard('Seat No.', student.rollNumber)),
              const SizedBox(width: 10),
              Expanded(child: _factCard('Attendance', 'Required')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRail() {
    return Column(
      children: [
        _railCard(
          title: 'Institution Seal',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _safe(template.schoolName, 'School Name'),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _modernDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _safe(template.examCenter, 'Exam center not set'),
                style: const TextStyle(fontSize: 10.2, color: _modernSlate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _railCard(
          title: 'Exam Details',
          child: Column(
            children: [
              _metaRow('Exam', _safe(template.examinationName, 'Not set')),
              _metaRow('Session', _safe(template.academicYear, 'Current')),
              _metaRow('Subjects', '${template.subjects.length} papers'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedulePanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Exam Schedule',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _modernDeep,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _lightAccent,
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
                      color: _accentColor,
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
                      color: _accentColor,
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
                      color: _accentColor,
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FBFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _accentColor.withValues(alpha: 0.08)),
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

  Widget _buildInstructionBand() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accentColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _lightAccent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              size: 16,
              color: _accentColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              template.instructions,
              style: const TextStyle(
                fontSize: 10.2,
                color: _modernSlate,
                height: 1.45,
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
        const SizedBox(width: 22),
        Expanded(child: _signatureBlock(template.signatureLabel2)),
      ],
    );
  }

  Widget _buildLogoBadge() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: _hasAsset(template.logoPath)
          ? Padding(
              padding: const EdgeInsets.all(10),
              child: Image.file(File(template.logoPath!), fit: BoxFit.contain),
            )
          : const Icon(Icons.school_rounded, size: 28, color: Colors.white),
    );
  }

  Widget _buildPhotoPanel() {
    final hasPhoto = template.showPhoto && _hasAsset(student.photoPath);
    return Container(
      width: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 116,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasPhoto
                ? Image.file(File(student.photoPath!), fit: BoxFit.cover)
                : const Icon(
                    Icons.person_rounded,
                    size: 36,
                    color: Color(0xFF8EA3BF),
                  ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Candidate Photo',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: _modernDeep,
            ),
          ),
        ],
      ),
    );
  }

  Widget _factCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentColor.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.4,
              color: _modernSlate,
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              color: _modernDeep,
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _railCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: _modernDeep,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9.6,
                fontWeight: FontWeight.w700,
                color: _modernSlate,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 10.2,
                fontWeight: FontWeight.w600,
                color: _modernDeep,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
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

  Widget _miniChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: _lightAccent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 9.4,
          fontWeight: FontWeight.w700,
          color: _accentColor,
        ),
      ),
    );
  }

  Widget _signatureBlock(String label) {
    return Column(
      children: [
        Container(height: 1.2, color: _accentColor.withValues(alpha: 0.3)),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: _modernDeep,
          ),
        ),
      ],
    );
  }
}

class ModernPdfBuilder {
  static pw.Widget build(
    pw.Context context,
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(20),
        border: pw.Border.all(color: const PdfColor(0.84, 0.9, 0.97), width: 1),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 20,
        verticalRadius: 20,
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
            if (_hasAsset(template.logoPath))
              pw.Positioned(
                right: 18,
                top: 84,
                bottom: 104,
                child: pw.Opacity(
                  opacity: 0.045,
                  child: pw.Image(
                    pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
                    fit: pw.BoxFit.contain,
                  ),
                ),
              ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildPdfHeader(template),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(18),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            flex: 8,
                            child: _buildPdfProfilePanel(template, student),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            flex: 5,
                            child: _buildPdfMetaRail(template),
                          ),
                        ],
                      ),
                      if (template.subjects.isNotEmpty) ...[
                        pw.SizedBox(height: 14),
                        _buildPdfSchedulePanel(template),
                      ],
                      if (template.instructions.trim().isNotEmpty) ...[
                        pw.SizedBox(height: 14),
                        _buildPdfInstructionBand(template),
                      ],
                      pw.SizedBox(height: 18),
                      _buildPdfFooter(template),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildPdfHeader(AdmitCardTemplate template) {
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: const pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [
            PdfColor(0.059, 0.153, 0.259),
            PdfColor(0.082, 0.396, 0.753),
          ],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              _buildPdfLogoBadge(template),
              pw.SizedBox(width: 14),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      _safe(template.schoolName, 'School Name'),
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      _safe(template.schoolAddress, 'School address'),
                      style: const pw.TextStyle(
                        fontSize: 10.2,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: pw.BoxDecoration(
                  color: const PdfColor(1, 1, 1, 0.12),
                  borderRadius: pw.BorderRadius.circular(12),
                  border: pw.Border.all(color: const PdfColor(1, 1, 1, 0.18)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Academic Year',
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _safe(template.academicYear, 'Current session'),
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _pdfHeaderChip('Admit Card'),
              _pdfHeaderChip(_safe(template.examinationName, 'Examination')),
              _pdfHeaderChip(_safe(template.examCenter, 'Exam Center')),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfProfilePanel(
    AdmitCardTemplate template,
    Student student,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.85, 0.9, 0.96)),
      ),
      child: pw.Column(
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildPdfPhotoPanel(template, student),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      student.name,
                      style: pw.TextStyle(
                        fontSize: 17,
                        fontWeight: pw.FontWeight.bold,
                        color: const PdfColor(0.059, 0.153, 0.259),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Roll ${student.rollNumber}  •  ${student.studentClass}-${student.section}',
                      style: pw.TextStyle(
                        fontSize: 10.2,
                        fontWeight: pw.FontWeight.bold,
                        color: const PdfColor(0.29, 0.365, 0.459),
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        _pdfMiniChip('Reg ${student.registrationNumber}'),
                        if (template.showDob)
                          _pdfMiniChip(
                            'DOB ${_safe(student.dateOfBirth, 'Not provided')}',
                          ),
                        if (template.showParentName)
                          _pdfMiniChip(
                            _safe(student.parentName, 'Guardian not set'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _pdfFactCard('Candidate ID', student.registrationNumber),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(child: _pdfFactCard('Seat No.', student.rollNumber)),
              pw.SizedBox(width: 8),
              pw.Expanded(child: _pdfFactCard('Attendance', 'Required')),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPdfMetaRail(AdmitCardTemplate template) {
    return pw.Column(
      children: [
        _pdfRailCard(
          title: 'Institution Seal',
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                _safe(template.schoolName, 'School Name'),
                style: pw.TextStyle(
                  fontSize: 10.2,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.059, 0.153, 0.259),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                _safe(template.examCenter, 'Exam center not set'),
                style: const pw.TextStyle(
                  fontSize: 9.4,
                  color: PdfColor(0.29, 0.365, 0.459),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        _pdfRailCard(
          title: 'Exam Details',
          child: pw.Column(
            children: [
              _pdfMetaRow('Exam', _safe(template.examinationName, 'Not set')),
              _pdfMetaRow('Session', _safe(template.academicYear, 'Current')),
              _pdfMetaRow('Subjects', '${template.subjects.length} papers'),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPdfSchedulePanel(AdmitCardTemplate template) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.85, 0.9, 0.96)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Exam Schedule',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.059, 0.153, 0.259),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: pw.BoxDecoration(
              color: const PdfColor(0.89, 0.95, 1),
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
              margin: const pw.EdgeInsets.only(bottom: 8),
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: pw.BoxDecoration(
                color: const PdfColor(0.972, 0.984, 1),
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: const PdfColor(0.89, 0.93, 0.97)),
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

  static pw.Widget _buildPdfInstructionBand(AdmitCardTemplate template) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.961, 0.976, 1),
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.84, 0.9, 0.97)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 26,
            height: 26,
            decoration: pw.BoxDecoration(
              color: const PdfColor(0.89, 0.95, 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Center(
              child: pw.Text(
                '!',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor(0.082, 0.396, 0.753),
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
                color: PdfColor(0.29, 0.365, 0.459),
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
        pw.SizedBox(width: 22),
        pw.Expanded(child: _pdfSignatureBlock(template.signatureLabel2)),
      ],
    );
  }

  static pw.Widget _buildPdfLogoBadge(AdmitCardTemplate template) {
    return pw.Container(
      width: 58,
      height: 58,
      decoration: pw.BoxDecoration(
        color: const PdfColor(1, 1, 1, 0.12),
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(1, 1, 1, 0.18)),
      ),
      padding: const pw.EdgeInsets.all(10),
      child: _hasAsset(template.logoPath)
          ? pw.Image(
              pw.MemoryImage(File(template.logoPath!).readAsBytesSync()),
              fit: pw.BoxFit.contain,
            )
          : pw.Center(
              child: pw.Text(
                'LOGO',
                style: pw.TextStyle(
                  fontSize: 9.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
            ),
    );
  }

  static pw.Widget _buildPdfPhotoPanel(
    AdmitCardTemplate template,
    Student student,
  ) {
    final hasPhoto = template.showPhoto && _hasAsset(student.photoPath);
    return pw.Container(
      width: 110,
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.969, 0.98, 0.996),
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: const PdfColor(0.86, 0.9, 0.96)),
      ),
      child: pw.Column(
        children: [
          pw.Container(
            width: 90,
            height: 108,
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: const PdfColor(0.86, 0.9, 0.96)),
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
          pw.SizedBox(height: 8),
          pw.Text(
            'Candidate Photo',
            style: pw.TextStyle(
              fontSize: 8.8,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.059, 0.153, 0.259),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfFactCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.972, 0.984, 1),
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: const PdfColor(0.89, 0.93, 0.97)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(
              fontSize: 8.6,
              color: PdfColor(0.29, 0.365, 0.459),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.059, 0.153, 0.259),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _pdfRailCard({
    required String title,
    required pw.Widget child,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(13),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: const PdfColor(0.85, 0.9, 0.96)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor(0.059, 0.153, 0.259),
            ),
          ),
          pw.SizedBox(height: 9),
          child,
        ],
      ),
    );
  }

  static pw.Widget _pdfMetaRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 7),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 58,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 8.8,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor(0.29, 0.365, 0.459),
              ),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9.6,
                fontWeight: pw.FontWeight.bold,
                color: const PdfColor(0.059, 0.153, 0.259),
              ),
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
        fontSize: 9.4,
        fontWeight: pw.FontWeight.bold,
        color: const PdfColor(0.082, 0.396, 0.753),
      ),
    );
  }

  static pw.Widget _pdfHeaderChip(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: pw.BoxDecoration(
        color: const PdfColor(1, 1, 1, 0.12),
        borderRadius: pw.BorderRadius.circular(999),
        border: pw.Border.all(color: const PdfColor(1, 1, 1, 0.18)),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.6,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    );
  }

  static pw.Widget _pdfMiniChip(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: pw.BoxDecoration(
        color: const PdfColor(0.89, 0.95, 1),
        borderRadius: pw.BorderRadius.circular(999),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.6,
          fontWeight: pw.FontWeight.bold,
          color: const PdfColor(0.082, 0.396, 0.753),
        ),
      ),
    );
  }

  static pw.Widget _pdfSignatureBlock(String label) {
    return pw.Column(
      children: [
        pw.Container(height: 1, color: const PdfColor(0.59, 0.71, 0.86)),
        pw.SizedBox(height: 8),
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9.4,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor(0.059, 0.153, 0.259),
          ),
        ),
      ],
    );
  }
}

bool _hasAsset(String? path) => path != null && File(path).existsSync();

String _safe(String? value, String fallback) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}
