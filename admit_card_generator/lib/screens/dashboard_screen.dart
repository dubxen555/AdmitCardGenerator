import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/admit_card_template.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../providers/workspace_provider.dart';
import '../utils/app_routes.dart';
import '../utils/constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _shellBackground = Color(0xFFEFF3F8);
  static const _sidebarBackground = Color(0xFF0E1F33);
  static const _sidebarAccent = Color(0xFF16324F);
  static const _textPrimary = Color(0xFF102A43);
  static const _textMuted = Color(0xFF62748A);
  static const _cardBorder = Color(0xFFE2E8F0);
  static const _tealAccent = Color(0xFF2E8B99);
  static const _amberAccent = Color(0xFFF0B56B);
  static const _roseAccent = Color(0xFFDD6B7C);
  static const _mintAccent = Color(0xFF78C6A3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadStudents();
      context.read<TemplateProvider>().loadTemplate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final students = studentProvider.students;
        final template = templateProvider.template;
        final classCounts = _buildClassCounts(students);
        final sectionCounts = _buildSectionCounts(students);
        final totalStudents = students.length;
        final totalClasses = classCounts.length;
        final studentsWithPhotos = students
            .where((student) => (student.photoPath ?? '').trim().isNotEmpty)
            .length;
        final photoCoverage = totalStudents == 0
            ? 0.0
            : studentsWithPhotos / totalStudents;
        final templateReadiness = _calculateTemplateReadiness(template);
        final activeSections = sectionCounts.length;
        final subjectCount = template.subjects.length;
        final isLoading = studentProvider.isLoading || templateProvider.isLoading;
        final heroSubtitle = totalStudents == 0
            ? 'Start by importing student data and configuring your admit card template.'
            : 'Manage your student roster, template assets, and printing workflow from one polished workspace.';

        final stats = [
          _MetricData(
            title: 'Student Records',
            value: '$totalStudents',
            detail: totalStudents == 0
                ? 'No students imported yet'
                : '${_safePercent(photoCoverage)} photo coverage',
            icon: Icons.badge_outlined,
            accent: const Color(0xFF1C4E80),
          ),
          _MetricData(
            title: 'Active Classes',
            value: '$totalClasses',
            detail: activeSections == 0
                ? 'No sections mapped'
                : '$activeSections sections configured',
            icon: Icons.account_tree_outlined,
            accent: _tealAccent,
          ),
          _MetricData(
            title: 'Template Readiness',
            value: _safePercent(templateReadiness),
            detail: '${template.templateName} layout in use',
            icon: Icons.auto_awesome_mosaic_outlined,
            accent: _amberAccent,
          ),
          _MetricData(
            title: 'Exam Subjects',
            value: '$subjectCount',
            detail: subjectCount == 0
                ? 'No subject blocks configured'
                : 'Ready for exam scheduling',
            icon: Icons.menu_book_outlined,
            accent: _roseAccent,
          ),
        ];

        final actions = [
          _DashboardAction(
            title: 'Students',
            subtitle: 'Import, edit, and organize student records.',
            icon: Icons.groups_2_outlined,
            accent: const Color(0xFF1C4E80),
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.students),
          ),
          _DashboardAction(
            title: 'Temp Studio',
            subtitle: 'Refine branding, subjects, and layout settings.',
            icon: Icons.draw_outlined,
            accent: _amberAccent,
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.templateEditor),
          ),
          _DashboardAction(
            title: 'Photo Center',
            subtitle: 'Review image readiness before generation.',
            icon: Icons.photo_library_outlined,
            accent: _mintAccent,
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.photoManager),
          ),
          _DashboardAction(
            title: 'Preview Cards',
            subtitle: 'Spot-check layouts before batch output.',
            icon: Icons.preview_outlined,
            accent: _tealAccent,
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.preview),
          ),
          _DashboardAction(
            title: 'Bulk Generate',
            subtitle: 'Create final admit cards for entire classes.',
            icon: Icons.layers_outlined,
            accent: _roseAccent,
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.bulkGenerate),
          ),
          _DashboardAction(
            title: 'Settings',
            subtitle: 'Adjust system defaults and preferences.',
            icon: Icons.settings_outlined,
            accent: const Color(0xFF64748B),
            onTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.settings),
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 1080;
            final content = SingleChildScrollView(
              padding: EdgeInsets.all(widget.embedded ? 0 : (isCompact ? 16 : 20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.embedded) ...[
                    _buildTopBar(context, isCompact),
                    const SizedBox(height: 16),
                  ],
                  _buildHeroBanner(
                    template: template,
                    subtitle: heroSubtitle,
                    isLoading: isLoading,
                    totalStudents: totalStudents,
                    totalClasses: totalClasses,
                    photoCoverage: photoCoverage,
                  ),
                  const SizedBox(height: 16),
                  _buildMetricsGrid(
                    stats: stats,
                    width: constraints.maxWidth,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildQuickActionsRow(actions),
                  const SizedBox(height: 18),
                  _buildInsightGrid(
                    context: context,
                    compact: constraints.maxWidth < 1200,
                    classCounts: classCounts,
                    sectionCounts: sectionCounts,
                    template: template,
                    totalStudents: totalStudents,
                    templateReadiness: templateReadiness,
                    isLoading: isLoading,
                  ),
                ],
              ),
            );

            if (widget.embedded) {
              return content;
            }

            return Scaffold(
              backgroundColor: _shellBackground,
              drawer: isCompact ? _buildCompactDrawer(context, totalStudents) : null,
              body: SafeArea(
                child: Row(
                  children: [
                    if (!isCompact)
                      _DashboardSidebar(
                        onStudentsTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.students),
                        onTemplateTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.templateEditor),
                        onBulkGenerateTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.bulkGenerate),
                        onSettingsTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.settings),
                        totalStudents: totalStudents,
                      ),
                    Expanded(child: content),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, bool isCompact) {
    final todayLabel = DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (isCompact)
          Builder(
            builder: (context) => IconButton.filledTonal(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
        if (isCompact)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Image.asset('assets/admit_logo.png', height: 40, width: 40, fit: BoxFit.cover),
          ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isCompact ? 620 : 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admissions Control Center',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: _textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                todayLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _textMuted,
                    ),
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isCompact ? 220 : 240),
          child: Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Workspace Settings'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner({
    required AdmitCardTemplate template,
    required String subtitle,
    required bool isLoading,
    required int totalStudents,
    required int totalClasses,
    required double photoCoverage,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F2138), Color(0xFF1C4E80), Color(0xFF2E8B99)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x220F2138),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final vertical = constraints.maxWidth < 840;

            final content = [
              Expanded(
                flex: vertical ? 0 : 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                      ),
                      child: const Text(
                        'Professional desktop dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      template.schoolName.trim().isEmpty
                          ? AppConstants.appName
                          : template.schoolName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.students),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _textPrimary,
                          ),
                          icon: const Icon(Icons.groups_2_outlined),
                          label: const Text('Manage Students'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.bulkGenerate),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                          ),
                          icon: const Icon(Icons.layers_outlined),
                          label: const Text('Generate Cards'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16, height: 16),
              Expanded(
                flex: vertical ? 0 : 4,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Readiness Snapshot',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _HeroStatRow(
                        label: 'Students loaded',
                        value: '$totalStudents',
                      ),
                      const SizedBox(height: 8),
                      _HeroStatRow(
                        label: 'Classes mapped',
                        value: '$totalClasses',
                      ),
                      const SizedBox(height: 8),
                      _HeroStatRow(
                        label: 'Photo readiness',
                        value: _safePercent(photoCoverage),
                      ),
                      const SizedBox(height: 12),
                      if (isLoading)
                        const LinearProgressIndicator(
                          minHeight: 8,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                          backgroundColor: Color(0x30FFFFFF),
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        )
                      else
                        _ProgressCapsule(
                          value: math.max(photoCoverage, 0.12),
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                        ),
                    ],
                  ),
                ),
              ),
            ];

            return vertical
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: content,
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: content,
                  );
          },
        ),
      ),
    );
  }

  Widget _buildMetricsGrid({
    required List<_MetricData> stats,
    required double width,
  }) {
    // A fixed-aspect-ratio GridView forces every card into a hard-coded
    // height. At the 4-column breakpoint that height was a few pixels too
    // short for the icon + title + value + detail stack, causing a
    // RenderFlex overflow on every card regardless of window width. A Wrap
    // of fixed-width, natural-height cards can never overflow like this —
    // each card just takes whatever height its own content needs.
    final crossAxisCount = width < 700
        ? 1
        : width < 1000
            ? 2
            : 4;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSpacing = 16.0 * (crossAxisCount - 1);
        final cardWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: stats
              .map((stat) => SizedBox(
                    width: cardWidth,
                    child: _MetricCard(data: stat),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildQuickActionsRow(List<_DashboardAction> actions) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fixed-width compact tiles that wrap naturally — this keeps the
        // whole action set visible near the top of the page (right after
        // the stats) instead of buried in a tall card at the bottom, so
        // users reach every workflow in one glance without scrolling.
        const tileWidth = 108.0;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions
              .map((action) => SizedBox(
                    width: tileWidth,
                    child: _QuickActionTile(action: action),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildInsightGrid({
    required BuildContext context,
    required bool compact,
    required Map<String, int> classCounts,
    required Map<String, int> sectionCounts,
    required AdmitCardTemplate template,
    required int totalStudents,
    required double templateReadiness,
    required bool isLoading,
  }) {
    final classDistribution = _buildClassDistributionCard(classCounts, totalStudents);
    final sectionOverview = _buildSectionOverviewCard(sectionCounts, totalStudents);
    final templateStatus = _buildTemplateStatusCard(template, templateReadiness, isLoading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        compact
            ? Column(
                children: [
                  classDistribution,
                  const SizedBox(height: 16),
                  sectionOverview,
                ],
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: classDistribution),
                    const SizedBox(width: 16),
                    Expanded(child: sectionOverview),
                  ],
                ),
              ),
        const SizedBox(height: 16),
        templateStatus,
      ],
    );
  }

  Widget _buildClassDistributionCard(Map<String, int> classCounts, int totalStudents) {
    final entries = classCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topEntries = entries.take(5).toList();
    final palette = [
      const Color(0xFF1C4E80),
      _tealAccent,
      _amberAccent,
      _mintAccent,
      _roseAccent,
    ];

    return _PanelCard(
      title: 'Class Distribution',
      subtitle: 'See where the highest admit card volume will come from.',
      trailing: Text(
        totalStudents == 0 ? 'Awaiting import' : '$totalStudents records',
        style: const TextStyle(color: _textMuted, fontWeight: FontWeight.w600),
      ),
      child: topEntries.isEmpty
          ? const _EmptyPanelState(
              icon: Icons.bar_chart_rounded,
              title: 'No class data available',
              subtitle: 'Import students to unlock analytics and distribution insights.',
            )
          : Column(
              children: [
                for (var i = 0; i < topEntries.length; i++) ...[
                  _DistributionRow(
                    label: topEntries[i].key,
                    value: topEntries[i].value,
                    maxValue: topEntries.first.value,
                    color: palette[i % palette.length],
                  ),
                  if (i != topEntries.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }

  Widget _buildTemplateStatusCard(
    AdmitCardTemplate template,
    double templateReadiness,
    bool isLoading,
  ) {
    final checks = [
      _ChecklistItem(
        label: 'School identity',
        passed: template.schoolName.trim().isNotEmpty,
      ),
      _ChecklistItem(
        label: 'Examination details',
        passed: template.examinationName.trim().isNotEmpty &&
            template.academicYear.trim().isNotEmpty,
      ),
      _ChecklistItem(
        label: 'Subject list',
        passed: template.subjects.isNotEmpty,
      ),
      _ChecklistItem(
        label: 'Print signatures',
        passed: template.signatureLabel1.trim().isNotEmpty &&
            template.signatureLabel2.trim().isNotEmpty,
      ),
      _ChecklistItem(
        label: 'Brand logo',
        passed: (template.logoPath ?? '').trim().isNotEmpty,
      ),
    ];

    return _PanelCard(
      title: 'Template Readiness',
      subtitle: 'Polish the printable card before generating exam sets.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FB),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          template.templateName,
          style: const TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _ProgressCapsule(
                  value: isLoading ? 0.0 : templateReadiness,
                  color: const Color(0xFF1C4E80),
                  backgroundColor: const Color(0xFFE6ECF3),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _safePercent(templateReadiness),
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...checks.map(
            (check) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    check.passed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: check.passed ? _mintAccent : const Color(0xFFB7C2CF),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      check.label,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionOverviewCard(Map<String, int> sectionCounts, int totalStudents) {
    final entries = sectionCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topSection = entries.isEmpty ? null : entries.first;

    return _PanelCard(
      title: 'Section Coverage',
      subtitle: 'Balance and quality checks across class sections.',
      trailing: Text(
        '${sectionCounts.length} sections',
        style: const TextStyle(color: _textMuted, fontWeight: FontWeight.w600),
      ),
      child: entries.isEmpty
          ? const _EmptyPanelState(
              icon: Icons.grid_view_rounded,
              title: 'No sections discovered',
              subtitle: 'Section analytics will appear here once student records are available.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _HighlightTile(
                        title: 'Top Section',
                        value: topSection!.key,
                        subtitle: '${topSection.value} students',
                        accent: _tealAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HighlightTile(
                        title: 'Average Load',
                        value: totalStudents == 0
                            ? '0'
                            : (totalStudents / math.max(sectionCounts.length, 1))
                                .toStringAsFixed(1),
                        subtitle: 'students per section',
                        accent: _amberAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entries
                      .take(8)
                      .map(
                        (entry) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F7FB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _cardBorder),
                          ),
                          child: Text(
                            'Section ${entry.key}: ${entry.value}',
                            style: const TextStyle(
                              color: _textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
    );
  }

  Widget _buildCompactDrawer(BuildContext context, int totalStudents) {
    return Drawer(
      backgroundColor: _sidebarBackground,
      child: SafeArea(
        child: _DashboardSidebar(
          onStudentsTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.students),
          onTemplateTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.templateEditor),
          onBulkGenerateTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.bulkGenerate),
          onSettingsTap: () => context.read<WorkspaceProvider>().selectRoute(AppRoutes.settings),
          totalStudents: totalStudents,
          compact: true,
        ),
      ),
    );
  }

  Map<String, int> _buildClassCounts(List<Student> students) {
    final counts = <String, int>{};
    for (final student in students) {
      final key = student.studentClass.trim();
      if (key.isEmpty) {
        continue;
      }
      counts.update(key, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  Map<String, int> _buildSectionCounts(List<Student> students) {
    final counts = <String, int>{};
    for (final student in students) {
      final key = student.section.trim();
      if (key.isEmpty) {
        continue;
      }
      counts.update(key, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  double _calculateTemplateReadiness(AdmitCardTemplate template) {
    final checks = [
      template.schoolName.trim().isNotEmpty,
      template.examinationName.trim().isNotEmpty,
      template.academicYear.trim().isNotEmpty,
      template.examCenter.trim().isNotEmpty,
      template.subjects.isNotEmpty,
      template.signatureLabel1.trim().isNotEmpty,
      template.signatureLabel2.trim().isNotEmpty,
      (template.logoPath ?? '').trim().isNotEmpty,
    ];
    final completed = checks.where((value) => value).length;
    return completed / checks.length;
  }

  static String _safePercent(double value) {
    final percent = (value * 100).clamp(0, 100).round();
    return '$percent%';
  }
}

class _DashboardSidebar extends StatelessWidget {
  const _DashboardSidebar({
    required this.onStudentsTap,
    required this.onTemplateTap,
    required this.onBulkGenerateTap,
    required this.onSettingsTap,
    required this.totalStudents,
    this.compact = false,
  });

  final VoidCallback onStudentsTap;
  final VoidCallback onTemplateTap;
  final VoidCallback onBulkGenerateTap;
  final VoidCallback onSettingsTap;
  final int totalStudents;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? double.infinity : 280,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: _DashboardScreenState._sidebarBackground,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/admit_logo.png',
                    height: 52,
                    width: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalStudents students in your current working set',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Navigation',
            style: TextStyle(
              color: Color(0x8FFFFFFF),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 14),
          const _SidebarItem(
            label: 'Dashboard',
            icon: Icons.space_dashboard_rounded,
            selected: true,
          ),
          _SidebarItem(
            label: 'Students',
            icon: Icons.groups_rounded,
            onTap: onStudentsTap,
          ),
          _SidebarItem(
            label: 'Template Studio',
            icon: Icons.design_services_rounded,
            onTap: onTemplateTap,
          ),
          _SidebarItem(
            label: 'Generate Cards',
            icon: Icons.print_rounded,
            onTap: onBulkGenerateTap,
          ),
          _SidebarItem(
            label: 'Settings',
            icon: Icons.settings_rounded,
            onTap: onSettingsTap,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _DashboardScreenState._sidebarAccent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Design Refresh',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sharper typography, analytics panels, and guided actions are now front and center.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final background = selected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent;
    final textColor = selected ? Colors.white : Colors.white.withValues(alpha: 0.76);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Colors.white12 : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: textColor),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color accent;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: data.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(data.icon, color: data.accent, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _DashboardScreenState._textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              data.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _DashboardScreenState._textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data.detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _DashboardScreenState._textMuted,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: _DashboardScreenState._textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: _DashboardScreenState._textMuted,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 12),
                  trailing!,
                ],
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  final String label;
  final int value;
  final int maxValue;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: _DashboardScreenState._textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '$value',
              style: const TextStyle(
                color: _DashboardScreenState._textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 12,
            backgroundColor: const Color(0xFFE9EEF5),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accent,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _DashboardScreenState._textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: _DashboardScreenState._textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardAction {
  const _DashboardAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _DashboardAction action;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: action.subtitle,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: action.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: action.accent.withValues(alpha: 0.25)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: action.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(action.icon, color: Colors.white, size: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  action.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _DashboardScreenState._textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressCapsule extends StatelessWidget {
  const _ProgressCapsule({
    required this.value,
    required this.color,
    required this.backgroundColor,
  });

  final double value;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 10,
        backgroundColor: backgroundColor,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class _HeroStatRow extends StatelessWidget {
  const _HeroStatRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _EmptyPanelState extends StatelessWidget {
  const _EmptyPanelState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FB),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, color: _DashboardScreenState._textMuted, size: 30),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              color: _DashboardScreenState._textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: _DashboardScreenState._textMuted,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ChecklistItem {
  const _ChecklistItem({
    required this.label,
    required this.passed,
  });

  final String label;
  final bool passed;
}