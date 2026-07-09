import 'dart:io';
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';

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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black54, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: double.infinity,
            height: 140,
            child: Stack(
              children: [
                if (template.logoPath != null && File(template.logoPath!).existsSync())
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.2,
                      child: Image.file(
                        File(template.logoPath!),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        template.schoolName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        template.schoolAddress,
                        style: const TextStyle(fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            color: Colors.grey.shade300,
            child: Center(
              child: Text(
                'ADMIT CARD - ${template.examinationName} (${template.academicYear})',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                Container(
                  width: 70,
                  height: 90,
                  decoration: BoxDecoration(
                    border: Border.all(),
                  ),
                  child: Image.file(
                    File(student.photoPath!),
                    fit: BoxFit.cover,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (template.subjects.isNotEmpty) ...[
            Container(
              color: Colors.grey.shade200,
              padding: const EdgeInsets.all(4),
              child: const Row(
                children: [
                  Expanded(child: Text('Subject', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Expanded(child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                  Expanded(child: Text('Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
                ],
              ),
            ),
            ...template.subjects.map((s) => Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey)),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(s.name, style: const TextStyle(fontSize: 10))),
                      Expanded(child: Text(s.date, style: const TextStyle(fontSize: 10))),
                      Expanded(child: Text(s.time, style: const TextStyle(fontSize: 10))),
                    ],
                  ),
                )),
            const SizedBox(height: 6),
          ],
          Text(
            'Instructions: ${template.instructions}',
            style: const TextStyle(fontSize: 9, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Text('____________________'),
                  Text(template.signatureLabel1, style: const TextStyle(fontSize: 10)),
                ],
              ),
              Column(
                children: [
                  const Text('____________________'),
                  Text(template.signatureLabel2, style: const TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text('$label:', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }
}
