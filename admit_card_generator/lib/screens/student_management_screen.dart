import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student.dart';
import '../providers/student_provider.dart';
import '../services/xlsx_service.dart';
import '../utils/app_routes.dart';
import '../widgets/app_shell.dart';
import 'add_edit_student_screen.dart' show showAddEditStudentDialog;

enum _SpreadsheetAction { downloadTemplate, uploadWorkbook }

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final XlsxService _xlsxService = XlsxService();
  String? _selectedClass;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadStudents();
    });
  }

  Future<void> _handleSpreadsheetAction(_SpreadsheetAction action) async {
    switch (action) {
      case _SpreadsheetAction.downloadTemplate:
        await _downloadWorkbookTemplate();
        return;
      case _SpreadsheetAction.uploadWorkbook:
        await _startWorkbookImportReview();
        return;
    }
  }

  Future<void> _downloadWorkbookTemplate() async {
    final messenger = ScaffoldMessenger.of(context);
    final savedPath = await _xlsxService.saveTemplateWorkbook();
    if (!mounted || savedPath == null) {
      return;
    }

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Excel template saved to $savedPath')),
      );
  }

  Future<void> _startWorkbookImportReview() async {
    final preview = await _xlsxService.pickAndPreviewWorkbook();
    if (!mounted || preview == null) {
      return;
    }

    final shouldImport = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _SpreadsheetImportDialog(preview: preview),
    );

    if (shouldImport != true || !preview.hasValidRows || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final count = await context.read<StudentProvider>().importStudents(
      preview.validRows.map((row) => row.student).toList(),
    );
    if (!mounted) {
      return;
    }

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Imported $count students successfully.')),
      );
  }

  Future<void> _openStudentForm([Student? student]) async {
    final result = await showAddEditStudentDialog(context, student: student);
    if (result == true && mounted) {
      context.read<StudentProvider>().loadStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        final filteredStudents = _selectedClass == null
            ? provider.students
            : provider.students
                  .where((s) => s.studentClass == _selectedClass)
                  .toList();

        final commandDeck = AppPanel(
          title: 'Roster Controls',
          subtitle:
              'Compact tools for filtering, importing, and tracking enrollment health.',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 640;

              final filterAndActions = Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String?>(
                      initialValue: _selectedClass,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Class Filter',
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Classes'),
                        ),
                        ...provider.classes.map(
                          (studentClass) => DropdownMenuItem<String?>(
                            value: studentClass,
                            child: Text(
                              studentClass,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedClass = value);
                      },
                    ),
                  ),
                  PopupMenuButton<_SpreadsheetAction>(
                    onSelected: _handleSpreadsheetAction,
                    tooltip: 'Excel import tools',
                    itemBuilder: (context) => const [
                      PopupMenuItem<_SpreadsheetAction>(
                        value: _SpreadsheetAction.downloadTemplate,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.download_rounded),
                          title: Text('Download Template'),
                          subtitle: Text('Get the sample Excel workbook'),
                        ),
                      ),
                      PopupMenuItem<_SpreadsheetAction>(
                        value: _SpreadsheetAction.uploadWorkbook,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.upload_file_outlined),
                          title: Text('Upload Excel'),
                          subtitle: Text('Review worksheet rows before import'),
                        ),
                      ),
                    ],
                    child: const _ImportMenuButton(),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openStudentForm(),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Add Student'),
                  ),
                ],
              );

              final stats = [
                _MiniStatCompact(
                  label: 'Visible Students',
                  value: '${filteredStudents.length}',
                  accent: const Color(0xFF1C4E80),
                  icon: Icons.visibility_outlined,
                ),
                _MiniStatCompact(
                  label: 'Classes',
                  value: '${provider.classes.length}',
                  accent: const Color(0xFF2E8B99),
                  icon: Icons.class_outlined,
                ),
                _MiniStatCompact(
                  label: 'Total Records',
                  value: '${provider.students.length}',
                  accent: const Color(0xFFF0B56B),
                  icon: Icons.badge_outlined,
                ),
              ];

              final statRow = isNarrow
                  ? Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: stats
                          .map((s) => SizedBox(width: 160, child: s))
                          .toList(),
                    )
                  : IntrinsicHeight(
                      child: Row(
                        children: [
                          for (var i = 0; i < stats.length; i++) ...[
                            if (i != 0) const SizedBox(width: 10),
                            Expanded(child: stats[i]),
                          ],
                        ],
                      ),
                    );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  filterAndActions,
                  const SizedBox(height: 14),
                  statRow,
                ],
              );
            },
          ),
        );

        final directoryPanel = provider.students.isEmpty
            ? _EmptyState(
                onAdd: () => _openStudentForm(),
                onImport: () =>
                    _handleSpreadsheetAction(_SpreadsheetAction.uploadWorkbook),
                onDownloadTemplate: () => _handleSpreadsheetAction(
                  _SpreadsheetAction.downloadTemplate,
                ),
              )
            : AppPanel(
                title: 'Student Directory',
                subtitle:
                    'Professional, scan-friendly roster cards that stay readable on smaller laptops.',
                trailing: Chip(
                  label: Text('${filteredStudents.length} visible'),
                ),
                child: SizedBox(
                  height: 420,
                  child: ListView.separated(
                    itemCount: filteredStudents.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      return _StudentTile(
                        student: student,
                        onEdit: () => _openStudentForm(student),
                        onDelete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Student'),
                              content: Text('Delete ${student.name}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            if (!context.mounted) {
                              return;
                            }
                            await context.read<StudentProvider>().deleteStudent(
                              student.id!,
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              );

        final content = provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  final shortHeight = constraints.maxHeight < 760;
                  if (shortHeight) {
                    return ListView(
                      children: [
                        commandDeck,
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 360),
                          child: directoryPanel,
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      commandDeck,
                      const SizedBox(height: 14),
                      Expanded(child: directoryPanel),
                    ],
                  );
                },
              );

        if (widget.embedded) {
          return content;
        }

        return AppShell(
          currentRoute: AppRoutes.students,
          title: 'Student Management',
          subtitle:
              'Keep enrollment data clean, searchable, and ready for admit card generation.',
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openStudentForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Student'),
          ),
          body: content,
        );
      },
    );
  }
}

class _SpreadsheetImportDialog extends StatelessWidget {
  const _SpreadsheetImportDialog({required this.preview});

  final XlsxImportPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 900;
          final stackedSections = constraints.maxWidth < 1050;

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: compact ? 760 : 980,
              maxHeight: compact ? 680 : 760,
            ),
            child: Padding(
              padding: EdgeInsets.all(compact ? 16 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: compact ? 44 : 52,
                        height: compact ? 44 : 52,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF1C4E80,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.fact_check_outlined,
                          color: Color(0xFF1C4E80),
                        ),
                      ),
                      SizedBox(width: compact ? 12 : 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Excel Import Review',
                              style:
                                  (compact
                                          ? theme.textTheme.titleLarge
                                          : theme.textTheme.headlineSmall)
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF102A43),
                                      ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preview.sourceName ?? 'Selected file',
                              maxLines: compact ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF62748A),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Review clean rows and failures before writing anything to the roster.',
                              style: TextStyle(
                                color: Color(0xFF62748A),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.pop(context, false),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _SpreadsheetReviewStat(
                        label: 'Ready to Import',
                        value: '${preview.validRows.length}',
                        accent: const Color(0xFF2E8B99),
                        icon: Icons.check_circle_outline,
                        compact: compact,
                      ),
                      _SpreadsheetReviewStat(
                        label: 'Failed Rows',
                        value: '${preview.invalidRows.length}',
                        accent: const Color(0xFFDB5C5C),
                        icon: Icons.error_outline_rounded,
                        compact: compact,
                      ),
                      _SpreadsheetReviewStat(
                        label: 'Detected File',
                        value: preview.sourceName ?? 'Workbook',
                        accent: const Color(0xFF1C4E80),
                        icon: Icons.description_outlined,
                        compactText: true,
                        compact: compact,
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  Expanded(
                    child: stackedSections
                        ? ListView(
                            children: [
                              SizedBox(
                                height: compact ? 250 : 300,
                                child: _SectionCard(
                                  title: 'Rows That Will Be Imported',
                                  subtitle: preview.hasValidRows
                                      ? 'These students passed validation and are ready to be added.'
                                      : 'No valid rows were found in this file.',
                                  compact: compact,
                                  child: preview.hasValidRows
                                      ? ListView.separated(
                                          itemCount: preview.validRows.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (context, index) =>
                                              _ValidSpreadsheetRowTile(
                                                row: preview.validRows[index],
                                                compact: compact,
                                              ),
                                        )
                                      : const _CenteredState(
                                          icon: Icons.inbox_outlined,
                                          title: 'Nothing ready to import',
                                          body:
                                              'Fix the workbook and try again, or download the template first.',
                                        ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: compact ? 230 : 280,
                                child: _SectionCard(
                                  title: 'Rows That Need Attention',
                                  subtitle: preview.hasErrors
                                      ? 'These rows will be skipped until their issues are fixed.'
                                      : 'No row-level issues were detected.',
                                  compact: compact,
                                  child: preview.hasErrors
                                      ? ListView.separated(
                                          itemCount: preview.invalidRows.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (context, index) =>
                                              _InvalidSpreadsheetRowTile(
                                                issue:
                                                    preview.invalidRows[index],
                                                compact: compact,
                                              ),
                                        )
                                      : const _CenteredState(
                                          icon: Icons.verified_outlined,
                                          title: 'No failed rows',
                                          body:
                                              'Everything in this file passed validation.',
                                        ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _SectionCard(
                                  title: 'Rows That Will Be Imported',
                                  subtitle: preview.hasValidRows
                                      ? 'These students passed validation and are ready to be added.'
                                      : 'No valid rows were found in this file.',
                                  compact: compact,
                                  child: preview.hasValidRows
                                      ? ListView.separated(
                                          itemCount: preview.validRows.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (context, index) =>
                                              _ValidSpreadsheetRowTile(
                                                row: preview.validRows[index],
                                                compact: compact,
                                              ),
                                        )
                                      : const _CenteredState(
                                          icon: Icons.inbox_outlined,
                                          title: 'Nothing ready to import',
                                          body:
                                              'Fix the workbook and try again, or download the template first.',
                                        ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 9,
                                child: _SectionCard(
                                  title: 'Rows That Need Attention',
                                  subtitle: preview.hasErrors
                                      ? 'These rows will be skipped until their issues are fixed.'
                                      : 'No row-level issues were detected.',
                                  compact: compact,
                                  child: preview.hasErrors
                                      ? ListView.separated(
                                          itemCount: preview.invalidRows.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (context, index) =>
                                              _InvalidSpreadsheetRowTile(
                                                issue:
                                                    preview.invalidRows[index],
                                                compact: compact,
                                              ),
                                        )
                                      : const _CenteredState(
                                          icon: Icons.verified_outlined,
                                          title: 'No failed rows',
                                          body:
                                              'Everything in this file passed validation.',
                                        ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  if (compact) ...[
                    Text(
                      preview.hasValidRows
                          ? 'Only the valid rows will be added when you continue.'
                          : 'This file cannot be imported until at least one valid row is present.',
                      style: const TextStyle(
                        color: Color(0xFF62748A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: preview.hasValidRows
                                ? () => Navigator.pop(context, true)
                                : null,
                            icon: const Icon(Icons.file_upload_outlined),
                            label: Text(
                              preview.hasValidRows
                                  ? 'Upload ${preview.validRows.length}'
                                  : 'Nothing to Upload',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preview.hasValidRows
                                ? 'Only the valid rows will be added when you continue.'
                                : 'This file cannot be imported until at least one valid row is present.',
                            style: const TextStyle(
                              color: Color(0xFF62748A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: preview.hasValidRows
                              ? () => Navigator.pop(context, true)
                              : null,
                          icon: const Icon(Icons.file_upload_outlined),
                          label: Text(
                            preview.hasValidRows
                                ? 'Upload ${preview.validRows.length} Students'
                                : 'Nothing to Upload',
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: EdgeInsets.all(compact ? 14 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: compact ? 14.5 : 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF102A43),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Color(0xFF62748A),
              fontSize: compact ? 11.8 : 12.5,
              height: 1.4,
            ),
          ),
          SizedBox(height: compact ? 12 : 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _SpreadsheetReviewStat extends StatelessWidget {
  const _SpreadsheetReviewStat({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
    this.compactText = false,
    this.compact = false,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData icon;
  final bool compactText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 180 : 220,
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 11.5 : 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: compactText ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFF102A43),
              fontSize: compact
                  ? (compactText ? 12.5 : 18)
                  : (compactText ? 14 : 22),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidSpreadsheetRowTile extends StatelessWidget {
  const _ValidSpreadsheetRowTile({required this.row, this.compact = false});

  final XlsxImportRow row;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final student = row.student;
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD9E8EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E8B99).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Row ${row.rowNumber}',
                  style: const TextStyle(
                    color: Color(0xFF2E8B99),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  student.name,
                  style: TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 13.5 : 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoChip(label: 'Roll', value: student.rollNumber),
              _InfoChip(label: 'Class', value: student.studentClass),
              _InfoChip(label: 'Section', value: student.section),
              _InfoChip(label: 'Reg', value: student.registrationNumber),
            ],
          ),
          if ((student.parentName ?? '').isNotEmpty ||
              (student.dateOfBirth ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              [
                if ((student.dateOfBirth ?? '').isNotEmpty)
                  'DOB: ${student.dateOfBirth}',
                if ((student.parentName ?? '').isNotEmpty)
                  'Parent: ${student.parentName}',
              ].join('   •   '),
              style: const TextStyle(
                color: Color(0xFF62748A),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvalidSpreadsheetRowTile extends StatelessWidget {
  const _InvalidSpreadsheetRowTile({required this.issue, this.compact = false});

  final XlsxImportIssue issue;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final summary = issue.values.entries
        .where((entry) => entry.value.trim().isNotEmpty)
        .take(4)
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('   •   ');

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF4C5C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDB5C5C).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  issue.rowNumber > 0 ? 'Row ${issue.rowNumber}' : 'File Issue',
                  style: const TextStyle(
                    color: Color(0xFFDB5C5C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            issue.reason,
            style: const TextStyle(
              color: Color(0xFF8A1C1C),
              fontWeight: FontWeight.w700,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              summary,
              style: const TextStyle(
                color: Color(0xFF62748A),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1C4E80).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF1C4E80), size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF102A43),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF62748A), height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.student,
    required this.onEdit,
    required this.onDelete,
  });

  final Student student;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        student.photoPath != null && File(student.photoPath!).existsSync();

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 900;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFFD8E7F7),
                          backgroundImage: hasPhoto
                              ? FileImage(File(student.photoPath!))
                              : null,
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
                        const SizedBox(width: 12),
                        Expanded(child: _StudentIdentity(student: student)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _InfoChip(
                          label: 'Reg',
                          value: student.registrationNumber,
                        ),
                        _InfoChip(label: 'Section', value: student.section),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        TextButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFFD8E7F7),
                      backgroundImage: hasPhoto
                          ? FileImage(File(student.photoPath!))
                          : null,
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
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 3,
                      child: _StudentIdentity(student: student),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: Wrap(
                        alignment: WrapAlignment.start,
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _InfoChip(
                            label: 'Reg',
                            value: student.registrationNumber,
                          ),
                          _InfoChip(label: 'Section', value: student.section),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        TextButton.icon(
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _StudentIdentity extends StatelessWidget {
  const _StudentIdentity({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          student.name,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF102A43),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Roll ${student.rollNumber}  |  ${student.studentClass}-${student.section}',
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF62748A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ImportMenuButton extends StatelessWidget {
  const _ImportMenuButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.table_view_outlined, size: 18, color: Color(0xFF1C4E80)),
          SizedBox(width: 8),
          Text(
            'Import Excel',
            style: TextStyle(
              color: Color(0xFF1C4E80),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.expand_more_rounded, size: 18, color: Color(0xFF64748B)),
        ],
      ),
    );
  }
}

class _MiniStatCompact extends StatelessWidget {
  const _MiniStatCompact({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  const SizedBox(width: 6),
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
              style: const TextStyle(
                color: Color(0xFF102A43),
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onAdd,
    required this.onImport,
    required this.onDownloadTemplate,
  });

  final VoidCallback onAdd;
  final VoidCallback onImport;
  final VoidCallback onDownloadTemplate;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      title: 'No student records yet',
      subtitle:
          'Build the roster by adding individuals or importing an Excel workbook from your school system.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : 320.0;

          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: available.clamp(220, 480)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C4E80).withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        size: 46,
                        color: Color(0xFF1C4E80),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Your roster is empty',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF102A43),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Download the template, fill it with student details, then upload the Excel workbook with a review step before import.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF62748A),
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: onAdd,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Student'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onDownloadTemplate,
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Download Template'),
                        ),
                        OutlinedButton.icon(
                          onPressed: onImport,
                          icon: const Icon(Icons.file_upload_outlined),
                          label: const Text('Upload Excel'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
