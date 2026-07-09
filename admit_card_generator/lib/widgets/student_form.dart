import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/student.dart';
import '../utils/constants.dart';

class StudentForm extends StatefulWidget {
  final Student? student;
  final bool isEditing;

  const StudentForm({super.key, this.student, this.isEditing = false});

  @override
  StudentFormState createState() => StudentFormState();
}

class StudentFormState extends State<StudentForm> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _rollController;
  late final TextEditingController _classController;
  late final TextEditingController _sectionController;
  late final TextEditingController _regController;
  late final TextEditingController _dobController;
  late final TextEditingController _parentController;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _rollController = TextEditingController(text: widget.student?.rollNumber ?? '');
    _classController = TextEditingController(text: widget.student?.studentClass ?? '');
    _sectionController = TextEditingController(text: widget.student?.section ?? '');
    _regController = TextEditingController(text: widget.student?.registrationNumber ?? '');
    _dobController = TextEditingController(text: widget.student?.dateOfBirth ?? '');
    _parentController = TextEditingController(text: widget.student?.parentName ?? '');
    _photoPath = widget.student?.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _classController.dispose();
    _sectionController.dispose();
    _regController.dispose();
    _dobController.dispose();
    _parentController.dispose();
    super.dispose();
  }

  Student get student => Student(
        id: widget.student?.id,
        name: _nameController.text.trim(),
        rollNumber: _rollController.text.trim(),
        studentClass: _classController.text.trim(),
        section: _sectionController.text.trim().toUpperCase(),
        registrationNumber: _regController.text.trim(),
        dateOfBirth: _dobController.text.trim().isEmpty ? null : _dobController.text.trim(),
        parentName: _parentController.text.trim().isEmpty ? null : _parentController.text.trim(),
        photoPath: _photoPath,
      );

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _photoPath = file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
          key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(),
                        borderRadius: BorderRadius.circular(4),
                        image: _photoPath != null && File(_photoPath!).existsSync()
                            ? DecorationImage(image: FileImage(File(_photoPath!)), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _photoPath == null
                          ? const Center(child: Icon(Icons.add_a_photo, size: 30))
                          : null,
                    ),
                    if (_photoPath != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => setState(() => _photoPath = null),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Student Name', border: OutlineInputBorder()),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _rollController,
                    decoration: const InputDecoration(labelText: 'Roll Number', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _regController,
                    decoration: const InputDecoration(labelText: 'Registration No', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _classController,
                    decoration: const InputDecoration(labelText: 'Class', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _sectionController.text.isNotEmpty && AppConstants.sections.contains(_sectionController.text)
                        ? _sectionController.text
                        : null,
                    decoration: const InputDecoration(labelText: 'Section', border: OutlineInputBorder()),
                    items: AppConstants.sections.map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (v) => _sectionController.text = v ?? '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth (optional)',
                border: OutlineInputBorder(),
                hintText: 'DD/MM/YYYY',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _parentController,
              decoration: const InputDecoration(
                labelText: 'Parent/Guardian Name (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
