import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../models/student.dart';
import '../services/csv_service.dart';
import 'add_edit_student_screen.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final CsvService _csvService = CsvService();
  String? _selectedClass;
  List<Student> _filteredStudents = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadStudents();
    });
  }

  void _filterStudents(List<Student> students) {
    setState(() {
      if (_selectedClass == null) {
        _filteredStudents = students;
      } else {
        _filteredStudents = students.where((s) => s.studentClass == _selectedClass).toList();
      }
    });
  }

  Future<void> _importCsv() async {
    final students = await _csvService.pickAndParseCsv();
    if (students.isNotEmpty) {
      if (!mounted) return;
      final count = await context.read<StudentProvider>().importStudents(students);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $count students successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            tooltip: 'Import CSV',
            onPressed: _importCsv,
          ),
        ],
      ),
      body: Consumer<StudentProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_filteredStudents.isEmpty && provider.students.isNotEmpty) {
            _filterStudents(provider.students);
          }

          if (provider.students.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No students added yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddEditStudentScreen()),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Student'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _importCsv,
                    icon: const Icon(Icons.file_upload),
                    label: const Text('Import from CSV'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    if (provider.classes.isNotEmpty)
                      DropdownButton<String>(
                        hint: const Text('All Classes'),
                        value: _selectedClass,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All Classes')),
                          ...provider.classes.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                        ],
                        onChanged: (v) {
                          setState(() => _selectedClass = v);
                          _filterStudents(provider.students);
                        },
                      ),
                    const Spacer(),
                    Text('${_filteredStudents.length} students'),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = _filteredStudents[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(student.name),
                        subtitle: Text('Roll: ${student.rollNumber} | Class: ${student.studentClass}-${student.section}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditStudentScreen(student: student),
                                ),
                              );
                              if (result == true && mounted) {
                                context.read<StudentProvider>().loadStudents();
                              }
                            } else if (value == 'delete') {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete Student'),
                                  content: Text('Delete ${student.name}?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true && mounted) {
                                await context.read<StudentProvider>().deleteStudent(student.id!);
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                            const PopupMenuItem(value: 'delete', child: Text('Delete')),
                          ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditStudentScreen()),
          );
          if (result == true && mounted) {
            context.read<StudentProvider>().loadStudents();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
