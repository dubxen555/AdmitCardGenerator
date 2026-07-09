import 'package:flutter/widgets.dart' as fw;
import 'package:pdf/widgets.dart' as pw;
import '../models/student.dart';
import '../models/admit_card_template.dart';
import 'classic_template.dart';
import 'modern_template.dart';
import 'minimal_template.dart';

class TemplateInfo {
  final int id;
  final String name;
  final String description;
  final fw.Widget Function(AdmitCardTemplate, Student) buildPreview;
  final pw.Widget Function(pw.Context, AdmitCardTemplate, Student) buildPdf;

  const TemplateInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.buildPreview,
    required this.buildPdf,
  });
}

final List<TemplateInfo> availableTemplates = [
  TemplateInfo(
    id: 0,
    name: 'Classic',
    description: 'Traditional admit card with header, subject table, and signatures',
    buildPreview: ClassicPreview.new,
    buildPdf: ClassicPdfBuilder.build,
  ),
  TemplateInfo(
    id: 1,
    name: 'Modern',
    description: 'Colorful bordered design with two-column layout and accent colors',
    buildPreview: ModernPreview.new,
    buildPdf: ModernPdfBuilder.build,
  ),
  TemplateInfo(
    id: 2,
    name: 'Minimal',
    description: 'Clean, compact design with thin separators and minimal borders',
    buildPreview: MinimalPreview.new,
    buildPdf: MinimalPdfBuilder.build,
  ),
];

TemplateInfo getTemplateById(int id) {
  return availableTemplates.firstWhere(
    (t) => t.id == id,
    orElse: () => availableTemplates.first,
  );
}
