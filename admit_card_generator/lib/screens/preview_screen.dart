import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../models/student.dart';
import '../services/print_service.dart';
import '../widgets/admit_card_widget.dart';
import 'package:printing/printing.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview Admit Card'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedStudent != null)
            IconButton(
              icon: const Icon(Icons.print),
              tooltip: 'Print',
              onPressed: () async {
                final tp = context.read<TemplateProvider>();
                await _printService.printSingle(tp.template, _selectedStudent!);
              },
            ),
          if (_selectedStudent != null)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: 'Export PDF',
              onPressed: () async {
                final tp = context.read<TemplateProvider>();
                final pdfData = await _printService.generateAdmitCardPdf(tp.template, _selectedStudent!);
                await Printing.sharePdf(
                  bytes: pdfData,
                  filename: 'admit_card_${_selectedStudent!.rollNumber}.pdf',
                );
              },
            ),
        ],
      ),
      body: Consumer2<StudentProvider, TemplateProvider>(
        builder: (context, sp, tp, _) {
          if (sp.students.isEmpty) {
            return const Center(
              child: Text('No students available. Add students first.', style: TextStyle(color: Colors.grey)),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child:                 DropdownButtonFormField<Student>(
                  decoration: const InputDecoration(
                    labelText: 'Select Student',
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selectedStudent,
                  items: sp.students.map((s) {
                    return DropdownMenuItem(value: s, child: Text('${s.name} (${s.rollNumber})'));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedStudent = v),
                ),
              ),
              if (_selectedStudent != null)
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: AdmitCardWidget(
                      template: tp.template,
                      student: _selectedStudent!,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
