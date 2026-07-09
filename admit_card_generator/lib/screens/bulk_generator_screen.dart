import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../services/print_service.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';
import '../widgets/admit_card_widget.dart';

class BulkGeneratorScreen extends StatefulWidget {
  const BulkGeneratorScreen({super.key});

  @override
  State<BulkGeneratorScreen> createState() => _BulkGeneratorScreenState();
}

class _BulkGeneratorScreenState extends State<BulkGeneratorScreen> {
  final PrintService _printService = PrintService();
  String? _selectedClass;
  Set<int> _selectedStudents = {};
  bool _selectAll = false;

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
        title: const Text('Bulk Generate'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Print Selected',
            onPressed: _selectedStudents.isNotEmpty ? _printSelected : null,
          ),
        ],
      ),
      body: Consumer2<StudentProvider, TemplateProvider>(
        builder: (context, sp, tp, _) {
          final students = _selectedClass == null
              ? sp.students
              : sp.students.where((s) => s.studentClass == _selectedClass).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (sp.classes.isNotEmpty)
                      DropdownButton<String>(
                        hint: const Text('All Classes'),
                        value: _selectedClass,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All Classes')),
                          ...sp.classes.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                        ],
                        onChanged: (v) {
                          setState(() {
                            _selectedClass = v;
                            _selectedStudents.clear();
                            _selectAll = false;
                          });
                        },
                      ),
                    if (_selectedClass != null)
                      TextButton.icon(
                        onPressed: _printWholeClass,
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('Print Class'),
                        style: TextButton.styleFrom(foregroundColor: Colors.purple),
                      ),
                    const Spacer(),
                    Text('${_selectedStudents.length} selected'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Checkbox(
                      value: _selectAll,
                      onChanged: (v) {
                        setState(() {
                          _selectAll = v ?? false;
                          if (_selectAll) {
                            _selectedStudents = students.map((s) => s.id!).toSet();
                          } else {
                            _selectedStudents.clear();
                          }
                        });
                      },
                    ),
                    Text('Select All (${students.length})'),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: students.isNotEmpty ? _generateAll : null,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate All'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: students.isEmpty
                    ? const Center(
                        child: Text('No students found. Add students first.', style: TextStyle(color: Colors.grey)),
                      )
                    : ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          final isSelected = _selectedStudents.contains(student.id);
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: CheckboxListTile(
                              value: isSelected,
                              onChanged: (v) {
                                setState(() {
                                  if (v == true) {
                                    _selectedStudents.add(student.id!);
                                  } else {
                                    _selectedStudents.remove(student.id!);
                                  }
                                  _selectAll = _selectedStudents.length == students.length;
                                });
                              },
                              title: Text(student.name),
                              subtitle: Text(
                                'Roll: ${student.rollNumber} | ${student.studentClass}-${student.section}',
                              ),
                              secondary: CircleAvatar(
                                backgroundColor: Colors.purple.shade100,
                                child: Text(
                                  student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _generateAll() async {
    final sp = context.read<StudentProvider>();
    final tp = context.read<TemplateProvider>();
    final students = _selectedClass == null
        ? sp.students
        : sp.students.where((s) => s.studentClass == _selectedClass).toList();

    if (students.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students to generate')),
      );
      return;
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _BulkPreviewScreen(
          template: tp.template,
          students: students,
        ),
      ),
    );
  }

  Future<void> _printSelected() async {
    final sp = context.read<StudentProvider>();
    final tp = context.read<TemplateProvider>();
    final students = sp.students.where((s) => _selectedStudents.contains(s.id)).toList();

    if (students.isEmpty) return;

    await _printService.printBulk(tp.template, students);
  }

  Future<void> _printWholeClass() async {
    if (_selectedClass == null) return;
    final sp = context.read<StudentProvider>();
    final tp = context.read<TemplateProvider>();
    final students = sp.students.where((s) => s.studentClass == _selectedClass).toList();

    if (students.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students in this class')),
      );
      return;
    }

    await _printService.printBulk(tp.template, students);
  }
}

class _BulkPreviewScreen extends StatelessWidget {
  final AdmitCardTemplate template;
  final List<Student> students;

  const _BulkPreviewScreen({
    required this.template,
    required this.students,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preview (${students.length} admit cards)'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () async {
              final printService = PrintService();
              await printService.printBulk(template, students);
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: students.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AdmitCardWidget(
              template: template,
              student: students[index],
            ),
          );
        },
      ),
    );
  }
}
