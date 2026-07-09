import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/admit_card_template.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../services/print_service.dart';
import '../utils/app_routes.dart';
import '../widgets/admit_card_widget.dart';
import '../widgets/app_shell.dart';

class BulkGeneratorScreen extends StatefulWidget {
  const BulkGeneratorScreen({super.key, this.embedded = false});

  final bool embedded;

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
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final hasAnyStudents = studentProvider.students.isNotEmpty;
        final students = _selectedClass == null
            ? studentProvider.students
            : studentProvider.students.where((s) => s.studentClass == _selectedClass).toList();

        final selectionDeck = AppPanel(
          title: 'Batch Command Bar',
          subtitle: 'Filter, stage, preview, and print from one tighter desktop control surface.',
          child: Column(
            children: [
              Wrap(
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
                        ...studentProvider.classes.map(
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
                        setState(() {
                          _selectedClass = value;
                          _selectedStudents.clear();
                          _selectAll = false;
                        });
                      },
                    ),
                  ),
                  FilterChip(
                    label: Text('Select All (${students.length})'),
                    selected: _selectAll,
                    onSelected: (value) {
                      setState(() {
                        _selectAll = value;
                        _selectedStudents =
                            value ? students.map((student) => student.id!).toSet() : <int>{};
                      });
                    },
                  ),
                  OutlinedButton.icon(
                    onPressed: students.isNotEmpty ? _generateAll : null,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Preview Batch'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _selectedStudents.isNotEmpty ? _printSelected : null,
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Print Selected'),
                  ),
                  if (_selectedClass != null)
                    OutlinedButton.icon(
                      onPressed: _printWholeClass,
                      icon: const Icon(Icons.print_outlined),
                      label: const Text('Print Whole Class'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stats = [
                    _MiniBatchStat(
                      label: 'Selected',
                      value: '${_selectedStudents.length}',
                      accent: const Color(0xFF1C4E80),
                      icon: Icons.check_circle_outline,
                    ),
                    _MiniBatchStat(
                      label: 'Visible',
                      value: '${students.length}',
                      accent: const Color(0xFF2E8B99),
                      icon: Icons.visibility_outlined,
                    ),
                    _MiniBatchStat(
                      label: 'Classes',
                      value: '${studentProvider.classes.length}',
                      accent: const Color(0xFFF0B56B),
                      icon: Icons.class_outlined,
                    ),
                  ];

                  final narrow = constraints.maxWidth < 640;

                  return Align(
                    alignment: Alignment.centerLeft,
                    child: narrow
                        ? Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: stats.map((s) => SizedBox(width: 140, child: s)).toList(),
                          )
                        : IntrinsicHeight(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < stats.length; i++) ...[
                                  if (i != 0) const SizedBox(width: 10),
                                  SizedBox(width: 140, child: stats[i]),
                                ],
                              ],
                            ),
                          ),
                  );
                },
              ),
            ],
          ),
        );

        final queuePanel = students.isEmpty
            ? _EmptyQueueState(
                filtered: _selectedClass != null,
                hasAnyStudents: hasAnyStudents,
                onClearFilter: () => setState(() {
                  _selectedClass = null;
                  _selectedStudents.clear();
                  _selectAll = false;
                }),
                onGoToStudents: () => Navigator.pushNamed(context, AppRoutes.students),
              )
            : AppPanel(
                title: 'Batch Queue',
                subtitle: 'Shorter, denser queue cards designed for both laptop and desktop viewports.',
                child: SizedBox(
                  height: 420,
                  child: ListView.separated(
                    itemCount: students.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final selected = _selectedStudents.contains(student.id);

                      return Container(
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FBFF),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: CheckboxListTile(
                          value: selected,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedStudents.add(student.id!);
                              } else {
                                _selectedStudents.remove(student.id!);
                              }
                              _selectAll = students.isNotEmpty &&
                                  _selectedStudents.length == students.length;
                            });
                          },
                          title: Text(
                            student.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            'Roll ${student.rollNumber}  |  ${student.studentClass}-${student.section}',
                            overflow: TextOverflow.ellipsis,
                          ),
                          secondary: CircleAvatar(
                            backgroundColor: const Color(0xFFE6EEF8),
                            child: Text(
                              student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                              style: const TextStyle(
                                color: Color(0xFF1C4E80),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );

        final content = LayoutBuilder(
          builder: (context, constraints) {
            final shortHeight = constraints.maxHeight < 760;
            if (shortHeight) {
              return ListView(
                children: [
                  selectionDeck,
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 360),
                    child: queuePanel,
                  ),
                ],
              );
            }

            return Column(
              children: [
                selectionDeck,
                const SizedBox(height: 14),
                Expanded(child: queuePanel),
              ],
            );
          },
        );

        if (widget.embedded) {
          return content;
        }

        return AppShell(
          currentRoute: AppRoutes.bulkGenerate,
          title: 'Bulk Generation',
          subtitle: 'Batch-select students, preview class-ready output, and send admit cards to print in one pass.',
          body: content,
        );
      },
    );
  }

  Future<void> _generateAll() async {
    final studentProvider = context.read<StudentProvider>();
    final templateProvider = context.read<TemplateProvider>();
    final students = _selectedClass == null
        ? studentProvider.students
        : studentProvider.students.where((s) => s.studentClass == _selectedClass).toList();

    if (students.isEmpty || !mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _BulkPreviewScreen(
          template: templateProvider.template,
          students: students,
        ),
      ),
    );
  }

  Future<void> _printSelected() async {
    final studentProvider = context.read<StudentProvider>();
    final templateProvider = context.read<TemplateProvider>();
    final students = studentProvider.students.where((s) => _selectedStudents.contains(s.id)).toList();

    if (students.isEmpty) {
      return;
    }

    await _printService.printBulk(templateProvider.template, students);
  }

  Future<void> _printWholeClass() async {
    if (_selectedClass == null) {
      return;
    }

    final studentProvider = context.read<StudentProvider>();
    final templateProvider = context.read<TemplateProvider>();
    final students = studentProvider.students.where((s) => s.studentClass == _selectedClass).toList();

    if (students.isEmpty) {
      return;
    }

    await _printService.printBulk(templateProvider.template, students);
  }
}

/// Fixed-height stat card so "Selected" / "Visible" / "Classes" always line
/// up, matching the pattern used on the Student Management and Template
/// Studio screens.
class _MiniBatchStat extends StatelessWidget {
  const _MiniBatchStat({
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
        height: 72,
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
                    style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w700),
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

/// Replaces the old plain centered text with a real empty state: fills the
/// space it's given (instead of collapsing to a small box with a huge dead
/// area beneath it), and gives the person something to actually do next —
/// clear the filter if one is active, or go add students if the roster
/// itself is empty.
class _EmptyQueueState extends StatelessWidget {
  const _EmptyQueueState({
    required this.filtered,
    required this.hasAnyStudents,
    required this.onClearFilter,
    required this.onGoToStudents,
  });

  final bool filtered;
  final bool hasAnyStudents;
  final VoidCallback onClearFilter;
  final VoidCallback onGoToStudents;

  @override
  Widget build(BuildContext context) {
    final title = filtered ? 'No students match this filter' : 'No eligible students';
    final subtitle = filtered
        ? 'Try a different class filter, or clear it to see everyone.'
        : 'Import or add students before starting a batch generation session.';

    return AppPanel(
      title: title,
      subtitle: subtitle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxHeight.isFinite ? constraints.maxHeight : 320.0;

          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: available.clamp(220, 480)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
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
                      child: Icon(
                        filtered ? Icons.filter_alt_off_outlined : Icons.groups_rounded,
                        size: 46,
                        color: const Color(0xFF1C4E80),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      filtered ? 'Nothing to show here' : 'No students to batch yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF102A43),
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      filtered
                          ? 'This class filter has no matching students in the roster.'
                          : 'Add students in the Students screen, then come back here to batch-generate admit cards.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF62748A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        if (filtered)
                          OutlinedButton.icon(
                            onPressed: onClearFilter,
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: const Text('Clear Filter'),
                          ),
                        ElevatedButton.icon(
                          onPressed: onGoToStudents,
                          icon: const Icon(Icons.groups_outlined),
                          label: Text(hasAnyStudents ? 'Manage Students' : 'Add Students'),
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

class _BulkPreviewScreen extends StatelessWidget {
  const _BulkPreviewScreen({
    required this.template,
    required this.students,
  });

  final AdmitCardTemplate template;
  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preview (${students.length} admit cards)'),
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