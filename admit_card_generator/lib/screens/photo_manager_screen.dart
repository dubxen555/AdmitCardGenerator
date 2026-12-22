import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../services/file_service.dart';
import '../utils/app_routes.dart';
import '../widgets/app_shell.dart';

class PhotoManagerScreen extends StatelessWidget {
  const PhotoManagerScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final studentsWithPhotos = studentProvider.students
            .where((student) => (student.photoPath ?? '').trim().isNotEmpty)
            .length;
        final missingPhotos =
            studentProvider.students.length - studentsWithPhotos;

        final content = LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 1120;
            final shortHeight = constraints.maxHeight < 760;

            final topGrid = Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: narrow ? constraints.maxWidth : 440,
                  child: AppPanel(
                    title: 'Brand Asset',
                    subtitle: 'Logo upload and print identity tools.',
                    child: _LogoManager(templateProvider: templateProvider),
                  ),
                ),
                SizedBox(
                  width: narrow ? constraints.maxWidth : 320,
                  child: AppPanel(
                    title: 'Coverage',
                    subtitle: 'Portrait readiness at a glance.',
                    // A Row of Expanded cards instead of a Wrap: three
                    // fixed-width stat cards didn't fit this column's
                    // width, so "Total" wrapped to its own row with a big
                    // blank gap beside it. Expanded cards always divide
                    // the available width evenly across all three, in one
                    // row, regardless of the column's width.
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _PhotoStat(
                              label: 'With Photos',
                              value: '$studentsWithPhotos',
                              accent: const Color(0xFF2E8B99),
                              icon: Icons.check_circle_outline,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PhotoStat(
                              label: 'Missing',
                              value: '$missingPhotos',
                              accent: const Color(0xFFF0B56B),
                              icon: Icons.error_outline,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PhotoStat(
                              label: 'Total',
                              value: '${studentProvider.students.length}',
                              accent: const Color(0xFF1C4E80),
                              icon: Icons.groups_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: narrow ? constraints.maxWidth : 260,
                  child: AppPanel(
                    title: 'Workflow',
                    subtitle: 'Recommended order for a clean print run.',
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StepLine(number: '1', label: 'Upload school logo'),
                        SizedBox(height: 10),
                        _StepLine(
                          number: '2',
                          label: 'Attach missing portraits',
                        ),
                        SizedBox(height: 10),
                        _StepLine(number: '3', label: 'Preview admit cards'),
                      ],
                    ),
                  ),
                ),
              ],
            );

            final portraitsPanel = AppPanel(
              title: 'Student Portraits',
              subtitle:
                  'A denser portrait management list built for small laptop windows.',
              trailing: Chip(label: Text('$studentsWithPhotos ready')),
              child: studentProvider.students.isEmpty
                  ? _EmptyPortraitsState(
                      onGoToStudents: () =>
                          Navigator.pushNamed(context, AppRoutes.students),
                    )
                  : SizedBox(
                      height: shortHeight ? 260 : 340,
                      child: ListView.separated(
                        itemCount: studentProvider.students.length.clamp(0, 30),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          return _StudentPhotoTile(
                            student: studentProvider.students[index],
                          );
                        },
                      ),
                    ),
            );

            return ListView(
              children: [topGrid, const SizedBox(height: 16), portraitsPanel],
            );
          },
        );

        if (embedded) {
          return content;
        }

        return AppShell(
          currentRoute: AppRoutes.photoManager,
          title: 'Photo Center',
          subtitle:
              'Manage school branding and student portraits from one responsive media workspace.',
          body: content,
        );
      },
    );
  }
}

class _LogoManager extends StatelessWidget {
  const _LogoManager({required this.templateProvider});

  final TemplateProvider templateProvider;

  @override
  Widget build(BuildContext context) {
    final logoPath = templateProvider.template.logoPath;
    final hasLogo = logoPath != null && File(logoPath).existsSync();

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 430;
        return stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LogoUploadBox(
                    hasLogo: hasLogo,
                    logoPath: logoPath,
                    templateProvider: templateProvider,
                  ),
                  const SizedBox(height: 14),
                  _LogoCopy(
                    hasLogo: hasLogo,
                    templateProvider: templateProvider,
                  ),
                ],
              )
            : Row(
                children: [
                  _LogoUploadBox(
                    hasLogo: hasLogo,
                    logoPath: logoPath,
                    templateProvider: templateProvider,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _LogoCopy(
                      hasLogo: hasLogo,
                      templateProvider: templateProvider,
                    ),
                  ),
                ],
              );
      },
    );
  }
}

class _LogoUploadBox extends StatelessWidget {
  const _LogoUploadBox({
    required this.hasLogo,
    required this.logoPath,
    required this.templateProvider,
  });

  final bool hasLogo;
  final String? logoPath;
  final TemplateProvider templateProvider;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickAndSaveLogo(context, templateProvider),
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD8E2ED)),
          image: hasLogo
              ? DecorationImage(
                  image: FileImage(File(logoPath!)),
                  fit: BoxFit.contain,
                )
              : null,
        ),
        child: !hasLogo
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 28),
                  SizedBox(height: 6),
                  Text('Upload', style: TextStyle(fontSize: 12)),
                ],
              )
            : null,
      ),
    );
  }
}

class _LogoCopy extends StatelessWidget {
  const _LogoCopy({required this.hasLogo, required this.templateProvider});

  final bool hasLogo;
  final TemplateProvider templateProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasLogo ? 'Logo uploaded successfully' : 'No logo uploaded yet',
          style: const TextStyle(
            color: Color(0xFF102A43),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Use a clean transparent asset for sharp printed output.',
          style: TextStyle(color: Color(0xFF62748A), fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickAndSaveLogo(context, templateProvider),
              icon: const Icon(Icons.upload_rounded),
              label: Text(hasLogo ? 'Replace Logo' : 'Upload Logo'),
            ),
            if (hasLogo)
              OutlinedButton.icon(
                onPressed: () => _persistLogo(context, templateProvider),
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Logo'),
              ),
            if (hasLogo)
              TextButton.icon(
                onPressed: () => _removeAndSaveLogo(context, templateProvider),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                ),
                label: const Text(
                  'Remove',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

Future<void> _pickAndSaveLogo(
  BuildContext context,
  TemplateProvider templateProvider,
) async {
  final picker = ImagePicker();
  final file = await picker.pickImage(source: ImageSource.gallery);
  if (!context.mounted) return;
  if (file == null) return;

  final savedPath = await FileService.saveImagePermanently(
    file.path,
    subfolder: 'logo',
    fileName: 'school_logo${file.path.contains('.') ? '.${file.path.split('.').last}' : '.png'}',
  );

  final oldPath = templateProvider.template.logoPath;
  if (oldPath != null && oldPath != savedPath) {
    await FileService.deleteImage(oldPath);
  }

  templateProvider.setLogoPath(savedPath);
  if (!context.mounted) return;
  await _persistLogo(
    context,
    templateProvider,
    successMessage: 'School logo saved.',
  );
}

Future<void> _removeAndSaveLogo(
  BuildContext context,
  TemplateProvider templateProvider,
) async {
  templateProvider.setLogoPath(null);
  await _persistLogo(
    context,
    templateProvider,
    successMessage: 'School logo removed.',
  );
}

Future<void> _persistLogo(
  BuildContext context,
  TemplateProvider templateProvider, {
  String successMessage = 'School logo saved.',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  await templateProvider.saveTemplate();
  messenger.clearSnackBars();
  messenger.showSnackBar(SnackBar(content: Text(successMessage)));
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 24,
          width: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFE8EFF7),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Color(0xFF1C4E80),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StudentPhotoTile extends StatelessWidget {
  const _StudentPhotoTile({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        student.photoPath != null && File(student.photoPath!).existsSync();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: hasPhoto
                ? FileImage(File(student.photoPath!))
                : null,
            backgroundColor: const Color(0xFFE6EEF8),
            child: hasPhoto
                ? null
                : Text(
                    student.name.isNotEmpty
                        ? student.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Color(0xFF1C4E80),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          SizedBox(
            width: 220,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${student.studentClass}-${student.section}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF62748A)),
                ),
              ],
            ),
          ),
          Chip(label: Text(hasPhoto ? 'Photo Ready' : 'Missing Photo')),
          OutlinedButton.icon(
            onPressed: () async {
              final picker = ImagePicker();
              final file = await picker.pickImage(source: ImageSource.gallery);
              if (file != null && context.mounted) {
                final savedPath = await FileService.saveImagePermanently(
                  file.path,
                  subfolder: 'photos',
                );
                if (student.photoPath != null && student.photoPath != savedPath) {
                  await FileService.deleteImage(student.photoPath!);
                }
                if (context.mounted) {
                  await context.read<StudentProvider>().updateStudent(
                    student.copyWith(photoPath: savedPath),
                  );
                }
              }
            },
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(hasPhoto ? 'Replace Photo' : 'Upload Photo'),
          ),
        ],
      ),
    );
  }
}

/// Fixed-height stat card so all three Coverage stats line up regardless
/// of label length, matching the pattern used across the other screens.
class _PhotoStat extends StatelessWidget {
  const _PhotoStat({
    required this.label,
    required this.value,
    required this.accent,
    this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: accent),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF102A43),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fills the space it's given and centers within it (instead of collapsing
/// to a small text-only box with a large dead area beneath it on tall
/// desktop windows), and gives a real next step instead of a dead end.
class _EmptyPortraitsState extends StatelessWidget {
  const _EmptyPortraitsState({required this.onGoToStudents});

  final VoidCallback onGoToStudents;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 260.0;

        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: available.clamp(200, 420)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C4E80).withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.portrait_outlined,
                      size: 42,
                      color: Color(0xFF1C4E80),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'No students to show photos for',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF102A43),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add students first, then come back here to attach or replace their portraits.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF62748A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: onGoToStudents,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Add Students'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
