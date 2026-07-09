import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/template_provider.dart';
import '../utils/app_routes.dart';
import '../widgets/app_shell.dart';

class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _examController = TextEditingController();
  final _yearController = TextEditingController();
  final _centerController = TextEditingController();
  final _instController = TextEditingController();
  final _sig1Controller = TextEditingController();
  final _sig2Controller = TextEditingController();

  // Persistent controllers for the subjects list. These are kept in sync
  // with template.subjects.length in _ensureSubjectControllers() rather than
  // being recreated on every build, which previously reset the cursor to
  // the start of the field on every keystroke.
  final List<TextEditingController> _subjectNameCtrls = [];
  final List<TextEditingController> _subjectDateCtrls = [];
  final List<TextEditingController> _subjectTimeCtrls = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final template = context.read<TemplateProvider>().template;
      _nameController.text = template.schoolName;
      _addressController.text = template.schoolAddress;
      _examController.text = template.examinationName;
      _yearController.text = template.academicYear;
      _centerController.text = template.examCenter;
      _instController.text = template.instructions;
      _sig1Controller.text = template.signatureLabel1;
      _sig2Controller.text = template.signatureLabel2;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _examController.dispose();
    _yearController.dispose();
    _centerController.dispose();
    _instController.dispose();
    _sig1Controller.dispose();
    _sig2Controller.dispose();
    for (final c in _subjectNameCtrls) {
      c.dispose();
    }
    for (final c in _subjectDateCtrls) {
      c.dispose();
    }
    for (final c in _subjectTimeCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncTemplate() {
    final provider = context.read<TemplateProvider>();
    provider.updateSchoolName(_nameController.text);
    provider.updateSchoolAddress(_addressController.text);
    provider.updateExaminationName(_examController.text);
    provider.updateAcademicYear(_yearController.text);
    provider.updateExamCenter(_centerController.text);
    provider.updateInstructions(_instController.text);
    provider.updateSignatureLabel1(_sig1Controller.text);
    provider.updateSignatureLabel2(_sig2Controller.text);
  }

  /// Keeps [_subjectNameCtrls] / [_subjectDateCtrls] / [_subjectTimeCtrls] in
  /// sync with the current subject count without ever recreating a
  /// controller for a subject that already has one, so typing keeps its
  /// cursor position and selection.
  void _ensureSubjectControllers(List<dynamic> subjects) {
    while (_subjectNameCtrls.length < subjects.length) {
      final i = _subjectNameCtrls.length;
      _subjectNameCtrls.add(TextEditingController(text: subjects[i].name));
      _subjectDateCtrls.add(TextEditingController(text: subjects[i].date));
      _subjectTimeCtrls.add(TextEditingController(text: subjects[i].time));
    }
    while (_subjectNameCtrls.length > subjects.length) {
      _subjectNameCtrls.removeLast().dispose();
      _subjectDateCtrls.removeLast().dispose();
      _subjectTimeCtrls.removeLast().dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TemplateProvider>(
      builder: (context, templateProvider, _) {
        final template = templateProvider.template;
        _ensureSubjectControllers(template.subjects);

        final content = LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 900;

            final institutionPanel = AppPanel(
              title: 'Institution & Exam Details',
              subtitle: 'Core information that appears at the top of every admit card.',
              child: _FormGroup(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'School Name'),
                    onChanged: (_) => _syncTemplate(),
                  ),
                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'School Address'),
                    onChanged: (_) => _syncTemplate(),
                  ),
                  _ResponsiveTwoUp(
                    first: TextField(
                      controller: _examController,
                      decoration: const InputDecoration(labelText: 'Examination Name'),
                      onChanged: (_) => _syncTemplate(),
                    ),
                    second: TextField(
                      controller: _yearController,
                      decoration: const InputDecoration(labelText: 'Academic Year'),
                      onChanged: (_) => _syncTemplate(),
                    ),
                  ),
                  TextField(
                    controller: _centerController,
                    decoration: const InputDecoration(labelText: 'Exam Center'),
                    onChanged: (_) => _syncTemplate(),
                  ),
                  TextField(
                    controller: _instController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Instructions',
                      hintText: 'Mention reporting time, items to bring, and exam hall rules.',
                    ),
                    onChanged: (_) => _syncTemplate(),
                  ),
                ],
              ),
            );

            // Right column intentionally holds only the two lightest panels
            // now — Visibility Controls and Signature Labels — so its total
            // height stays close to the single Institution panel on the
            // left instead of towering over it. Readiness Snapshot moved
            // to a full-width strip below, where it reads better anyway.
            final controlsColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPanel(
                  title: 'Visibility Controls',
                  subtitle: 'Decide what appears on each generated admit card.',
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilterChip(
                        label: const Text('Show Photo'),
                        selected: template.showPhoto,
                        onSelected: templateProvider.toggleShowPhoto,
                      ),
                      FilterChip(
                        label: const Text('Show Date of Birth'),
                        selected: template.showDob,
                        onSelected: templateProvider.toggleShowDob,
                      ),
                      FilterChip(
                        label: const Text('Show Parent Name'),
                        selected: template.showParentName,
                        onSelected: templateProvider.toggleShowParentName,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppPanel(
                  title: 'Signature Labels',
                  subtitle: 'Set the sign-off labels that appear beneath the card.',
                  child: _FormGroup(
                    children: [
                      TextField(
                        controller: _sig1Controller,
                        decoration: const InputDecoration(labelText: 'Signature Label 1'),
                        onChanged: (_) => _syncTemplate(),
                      ),
                      TextField(
                        controller: _sig2Controller,
                        decoration: const InputDecoration(labelText: 'Signature Label 2'),
                        onChanged: (_) => _syncTemplate(),
                      ),
                    ],
                  ),
                ),
              ],
            );

            return ListView(
              children: [
                AppPanel(
                  title: 'Layout Selection',
                  subtitle: 'Choose a visual template and save the current configuration without leaving the studio.',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        width: wide ? 420 : double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FBFF),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF4E8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.style_rounded, color: Color(0xFFCE7E2A)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    template.templateName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF102A43),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Current active print layout',
                                    style: TextStyle(color: Color(0xFF62748A), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.templatePicker),
                        icon: const Icon(Icons.dashboard_customize_outlined),
                        label: const Text('Choose Layout'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          _syncTemplate();
                          templateProvider.saveTemplate();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Template saved')),
                          );
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Template'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: institutionPanel),
                      const SizedBox(width: 14),
                      Expanded(flex: 4, child: controlsColumn),
                    ],
                  )
                else
                  Column(
                    children: [
                      institutionPanel,
                      const SizedBox(height: 14),
                      controlsColumn,
                    ],
                  ),
                const SizedBox(height: 14),
                AppPanel(
                  title: 'Readiness Snapshot',
                  subtitle: 'Quick publishing health before you generate cards.',
                  child: LayoutBuilder(
                    builder: (context, snapshotConstraints) {
                      final facts = [
                        _ReadinessStat(
                          label: 'Active layout',
                          value: template.templateName,
                          accent: const Color(0xFF1C4E80),
                          icon: Icons.style_outlined,
                        ),
                        _ReadinessStat(
                          label: 'Subject blocks',
                          value: '${template.subjects.length}',
                          accent: const Color(0xFF2E8B99),
                          icon: Icons.event_note_outlined,
                        ),
                        _ReadinessStat(
                          label: 'School name set',
                          value: template.schoolName.trim().isEmpty ? 'No' : 'Yes',
                          accent: const Color(0xFFF0B56B),
                          icon: Icons.school_outlined,
                        ),
                      ];

                      final statsNarrow = snapshotConstraints.maxWidth < 640;

                      return statsNarrow
                          ? Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: facts.map((f) => SizedBox(width: 200, child: f)).toList(),
                            )
                          : IntrinsicHeight(
                              child: Row(
                                children: [
                                  for (var i = 0; i < facts.length; i++) ...[
                                    if (i != 0) const SizedBox(width: 10),
                                    Expanded(child: facts[i]),
                                  ],
                                ],
                              ),
                            );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                AppPanel(
                  title: 'Subjects & Schedule',
                  subtitle: 'Organize the exam line-up in a compact list that works on both smaller laptops and larger desktops.',
                  trailing: OutlinedButton.icon(
                    onPressed: templateProvider.addSubject,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Subject'),
                  ),
                  child: template.subjects.isEmpty
                      ? const SizedBox(
                          height: 140,
                          child: Center(
                            child: Text(
                              'No subjects added yet. Start by creating the first exam entry.',
                              style: TextStyle(color: Color(0xFF62748A)),
                            ),
                          ),
                        )
                      : Column(
                          children: List.generate(template.subjects.length, (index) {
                            final subject = template.subjects[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: index == template.subjects.length - 1 ? 0 : 10),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FBFF),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 220,
                                      child: TextField(
                                        controller: _subjectNameCtrls[index],
                                        decoration: const InputDecoration(labelText: 'Subject'),
                                        onChanged: (value) {
                                          subject.name = value;
                                          templateProvider.updateSubject(index, subject);
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 170,
                                      child: TextField(
                                        controller: _subjectDateCtrls[index],
                                        decoration: const InputDecoration(labelText: 'Date'),
                                        onChanged: (value) {
                                          subject.date = value;
                                          templateProvider.updateSubject(index, subject);
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 170,
                                      child: TextField(
                                        controller: _subjectTimeCtrls[index],
                                        decoration: const InputDecoration(labelText: 'Time'),
                                        onChanged: (value) {
                                          subject.time = value;
                                          templateProvider.updateSubject(index, subject);
                                        },
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      onPressed: () => templateProvider.removeSubject(index),
                                      icon: const Icon(Icons.delete_outline_rounded),
                                      color: Colors.red,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                ),
              ],
            );
          },
        );

        if (widget.embedded) {
          return content;
        }

        return AppShell(
          currentRoute: AppRoutes.templateEditor,
          title: 'Template Studio',
          subtitle: 'Shape the printable admit card with branding, exam metadata, and subject scheduling.',
          body: content,
        );
      },
    );
  }
}

class _FormGroup extends StatelessWidget {
  const _FormGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ResponsiveTwoUp extends StatelessWidget {
  const _ResponsiveTwoUp({
    required this.first,
    required this.second,
  });

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              first,
              const SizedBox(height: 14),
              second,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 14),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

/// A fixed-height fact card for the Readiness Snapshot strip. Mirrors the
/// equal-height stat card pattern used on the Student Management screen so
/// the two screens feel consistent, and so a long value/label never makes
/// one card taller than its neighbors.
class _ReadinessStat extends StatelessWidget {
  const _ReadinessStat({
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