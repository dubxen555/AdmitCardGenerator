import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/student.dart';
import '../services/file_service.dart';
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
      final savedPath = await FileService.saveImagePermanently(
        file.path,
        subfolder: 'photos',
      );
      if (_photoPath != null && _photoPath != savedPath) {
        await FileService.deleteImage(_photoPath!);
      }
      setState(() => _photoPath = savedPath);
    }
  }

  // NOTE: this form is now designed to live inside a compact modal dialog
  // (AddEditStudentDialog), which already provides its own
  // SingleChildScrollView + bounded height. It intentionally does NOT wrap
  // itself in another scroll view here — nesting two scrollables was part
  // of what made the old version feel like a page crammed into a box.
  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPhotoAndName(context),
          const SizedBox(height: 22),
          const _SectionLabel('IDENTITY & PLACEMENT'),
          const SizedBox(height: 10),
          _responsiveTwoUp(
            first: TextFormField(
              controller: _rollController,
              decoration: const InputDecoration(labelText: 'Roll Number *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            second: TextFormField(
              controller: _regController,
              decoration: const InputDecoration(labelText: 'Registration No *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
          ),
          const SizedBox(height: 12),
          _responsiveTwoUp(
            first: TextFormField(
              controller: _classController,
              decoration: const InputDecoration(labelText: 'Class *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            second: DropdownButtonFormField<String>(
              initialValue: _sectionController.text.isNotEmpty &&
                      AppConstants.sections.contains(_sectionController.text)
                  ? _sectionController.text
                  : null,
              decoration: const InputDecoration(labelText: 'Section'),
              items: AppConstants.sections
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _sectionController.text = v ?? ''),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('ADDITIONAL DETAILS (OPTIONAL)'),
          const SizedBox(height: 10),
          _responsiveTwoUp(
            first: TextFormField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth',
                hintText: 'DD/MM/YYYY',
              ),
            ),
            second: TextFormField(
              controller: _parentController,
              decoration: const InputDecoration(labelText: 'Parent/Guardian Name'),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  /// Small circular avatar sitting inline next to the name field, instead
  /// of a large square photo card stacked above everything. Tapping the
  /// avatar (or the small edit badge) opens the picker directly.
  Widget _buildPhotoAndName(BuildContext context) {
    final hasPhoto = _photoPath != null && File(_photoPath!).existsSync();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _pickPhoto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD5DEE8)),
                  image: hasPhoto
                      ? DecorationImage(image: FileImage(File(_photoPath!)), fit: BoxFit.cover)
                      : null,
                ),
                child: !hasPhoto
                    ? const Icon(Icons.add_a_photo_outlined, size: 22, color: Color(0xFF62748A))
                    : null,
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1C4E80),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasPhoto ? Icons.edit_rounded : Icons.add_rounded,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Student Name *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              if (hasPhoto) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () {
                    if (_photoPath != null) {
                      FileService.deleteImage(_photoPath!);
                    }
                    setState(() => _photoPath = null);
                  },
                  child: const Text(
                    'Remove photo',
                    style: TextStyle(
                      color: Color(0xFFD64545),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _responsiveTwoUp({
    required Widget first,
    required Widget second,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 420;
        return stacked
            ? Column(
                children: [
                  first,
                  const SizedBox(height: 12),
                  second,
                ],
              )
            : Row(
                children: [
                  Expanded(child: first),
                  const SizedBox(width: 12),
                  Expanded(child: second),
                ],
              );
      },
    );
  }
}

/// Small uppercase caption used instead of the old large title + paragraph
/// subtitle headers — those made sense as page section headers, but read
/// as oversized inside a compact dialog.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    );
  }
}