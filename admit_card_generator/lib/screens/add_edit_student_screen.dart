import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../models/student.dart';
import '../widgets/student_form.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;

  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<StudentFormState>();

  bool get _isEditing => widget.student != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Student' : 'Add Student'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: StudentForm(student: widget.student, isEditing: _isEditing, key: _formKey),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveStudent,
        icon: Icon(_isEditing ? Icons.save : Icons.add),
        label: Text(_isEditing ? 'Save Changes' : 'Add Student'),
      ),
    );
  }

  Future<void> _saveStudent() async {
    final formState = _formKey.currentState;
    if (formState == null) return;
    if (!formState.formKey.currentState!.validate()) return;

    final studentData = formState.student;
    final provider = context.read<StudentProvider>();

    if (_isEditing) {
      await provider.updateStudent(studentData);
    } else {
      await provider.addStudent(studentData);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }
}
