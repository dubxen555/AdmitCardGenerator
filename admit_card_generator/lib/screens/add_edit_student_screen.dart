import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../providers/student_provider.dart';
import '../widgets/student_form.dart';

/// Opens the Add/Edit Student form as a centered modal dialog instead of a
/// full-screen route. This keeps the app's sidebar shell visible (dimmed)
/// behind it, which matches how most desktop apps handle quick create/edit
/// forms, and lets the dialog size itself relative to the actual window
/// instead of assuming a full-screen canvas.
///
/// Returns `true` if the student was created/updated, `null`/`false` if the
/// dialog was cancelled or dismissed.
Future<bool?> showAddEditStudentDialog(BuildContext context, {Student? student}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AddEditStudentDialog(student: student),
  );
}

class AddEditStudentDialog extends StatefulWidget {
  final Student? student;

  const AddEditStudentDialog({super.key, this.student});

  @override
  State<AddEditStudentDialog> createState() => _AddEditStudentDialogState();
}

class _AddEditStudentDialogState extends State<AddEditStudentDialog> {
  final _formKey = GlobalKey<StudentFormState>();
  bool _isSaving = false;

  bool get _isEditing => widget.student != null;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    // Responsive sizing: on a small laptop window the dialog takes up most
    // of the width, but on a large desktop monitor it caps out instead of
    // stretching into an uncomfortably wide form.
    final dialogWidth = size.width < 760
        ? size.width * 0.94
        : (size.width * 0.55).clamp(560.0, 760.0);
    final dialogHeight = (size.height * 0.85).clamp(440.0, 680.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogWidth, maxHeight: dialogHeight),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: StudentForm(
                    student: widget.student,
                    isEditing: _isEditing,
                    key: _formKey,
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // Single header now — no more AppBar + hero banner saying the same
    // thing twice. This alone reclaims ~90px of vertical space versus the
    // old full-screen version.
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF15314D), Color(0xFF1C4E80)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _isEditing ? Icons.edit_note_rounded : Icons.person_add_alt_1_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isEditing ? 'Update Student Record' : 'Create Student Record',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isEditing ? 'Editing enrollment details' : 'Adding a new enrollment',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            splashRadius: 20,
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.end,
        children: [
          OutlinedButton.icon(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveStudent,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Icon(_isEditing ? Icons.save_outlined : Icons.add_rounded),
            label: Text(_isSaving
                ? 'Saving...'
                : (_isEditing ? 'Save Changes' : 'Create Student')),
          ),
        ],
      ),
    );
  }

  Future<void> _saveStudent() async {
    final formState = _formKey.currentState;
    if (formState == null) return;
    if (!formState.formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final studentData = formState.student;
    final provider = context.read<StudentProvider>();

    try {
      if (_isEditing) {
        await provider.updateStudent(studentData);
      } else {
        await provider.addStudent(studentData);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}