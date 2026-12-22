import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../services/print_service.dart';
import '../utils/app_routes.dart';
import '../widgets/admit_card_widget.dart';
import '../widgets/app_shell.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  Student? _selectedStudent;
  final PrintService _printService = PrintService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final Widget content = studentProvider.students.isEmpty
            ? const AppPanel(
                title: 'No students available',
                subtitle: 'Add or import at least one student record to preview a generated admit card.',
                child: Center(
                  child: Text(
                    'The preview area becomes available once student data exists.',
                    style: TextStyle(color: Color(0xFF62748A)),
                  ),
                ),
              )
            : Column(
                children: [
                  AppPanel(
                    title: 'Preview Selection',
                    subtitle: 'Choose a student and inspect how the current template renders in real output.',
                    child: Column(
                      children: [
                        DropdownButtonFormField<Student>(
                          initialValue: _selectedStudent,
                          decoration: const InputDecoration(
                            labelText: 'Select Student',
                          ),
                          items: studentProvider.students
                              .map(
                                (student) => DropdownMenuItem<Student>(
                                  value: student,
                                  child: Text('${student.name} (${student.rollNumber})'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _selectedStudent = value),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _selectedStudent == null
                                  ? null
                                  : () async {
                                      await _printService.printSingle(
                                        templateProvider.template,
                                        _selectedStudent!,
                                      );
                                    },
                              icon: const Icon(Icons.print_outlined),
                              label: const Text('Print'),
                            ),
                            ElevatedButton.icon(
                              onPressed: _selectedStudent == null
                                  ? null
                                  : () async {
                                      final pdfData = await _printService.generateAdmitCardPdf(
                                        templateProvider.template,
                                        _selectedStudent!,
                                      );
                                      await Printing.sharePdf(
                                        bytes: pdfData,
                                        filename: 'admit_card_${_selectedStudent!.rollNumber}.pdf',
                                      );
                                    },
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('Export PDF'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: AppPanel(
                      title: 'Live Card Canvas',
                      subtitle: 'The preview pane now scrolls safely on smaller laptops instead of overflowing.',
                      child: _selectedStudent == null
                          ? const Center(
                              child: Text(
                                'Select a student to render the admit card.',
                                style: TextStyle(color: Color(0xFF62748A)),
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: constraints.maxWidth,
                                      ),
                                      child: AdmitCardWidget(
                                        template: templateProvider.template,
                                        student: _selectedStudent!,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              );

        if (widget.embedded) {
          return content;
        }

        return AppShell(
          currentRoute: AppRoutes.preview,
          title: 'Admit Card Preview',
          subtitle: 'Inspect a live student card before sending output to the printer or exporting a PDF.',
          body: content,
        );
      },
    );
  }
}
