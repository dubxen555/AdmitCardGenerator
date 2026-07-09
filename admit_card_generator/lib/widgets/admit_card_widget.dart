import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';
import '../templates/template_base.dart';

class AdmitCardWidget extends StatelessWidget {
  final AdmitCardTemplate template;
  final Student student;

  const AdmitCardWidget({
    super.key,
    required this.template,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    final t = getTemplateById(template.templateType);
    return t.buildPreview(template, student);
  }
}
