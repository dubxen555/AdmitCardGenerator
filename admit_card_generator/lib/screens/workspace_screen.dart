import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/workspace_provider.dart';
import '../utils/app_routes.dart';
import '../widgets/app_shell.dart';
import 'bulk_generator_screen.dart';
import 'dashboard_screen.dart';
import 'photo_manager_screen.dart';
import 'preview_screen.dart';
import 'settings_screen.dart';
import 'student_management_screen.dart';
import 'template_editor_screen.dart';

class WorkspaceScreen extends StatelessWidget {
  const WorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkspaceProvider>(
      builder: (context, workspace, _) {
        final route = workspace.currentRoute;
        final sections = <String, Widget>{
          AppRoutes.dashboard: const DashboardScreen(embedded: true),
          AppRoutes.students: const StudentManagementScreen(embedded: true),
          AppRoutes.templateEditor: const TemplateEditorScreen(embedded: true),
          AppRoutes.photoManager: const PhotoManagerScreen(embedded: true),
          AppRoutes.preview: const PreviewScreen(embedded: true),
          AppRoutes.bulkGenerate: const BulkGeneratorScreen(embedded: true),
          AppRoutes.settings: const SettingsScreen(embedded: true),
        };

        final metadata = _sectionMeta(route);

        return AppShell(
          currentRoute: route,
          title: metadata.title,
          subtitle: metadata.subtitle,
          actions: metadata.actions(context),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(route),
              child: sections[route] ?? const DashboardScreen(embedded: true),
            ),
          ),
        );
      },
    );
  }
}

({String title, String subtitle, List<Widget> Function(BuildContext) actions}) _sectionMeta(
  String route,
) {
  switch (route) {
    case AppRoutes.students:
      return (
        title: 'Student Management',
        subtitle: 'Keep enrollment data clean, searchable, and ready for admit card generation.',
        actions: (context) => [],
      );
    case AppRoutes.templateEditor:
      return (
        title: 'Template Studio',
        subtitle: 'Shape the printable admit card with branding, exam metadata, and subject scheduling.',
        actions: (context) => [],
      );
    case AppRoutes.photoManager:
      return (
        title: 'Photo Center',
        subtitle: 'Manage school branding and student portraits from one responsive media workspace.',
        actions: (context) => [],
      );
    case AppRoutes.preview:
      return (
        title: 'Admit Card Preview',
        subtitle: 'Inspect a live student card before sending output to the printer or exporting a PDF.',
        actions: (context) => [],
      );
    case AppRoutes.bulkGenerate:
      return (
        title: 'Bulk Generation',
        subtitle: 'Batch-select students, preview class-ready output, and print admit cards in one flow.',
        actions: (context) => [],
      );
    case AppRoutes.settings:
      return (
        title: 'Workspace Settings',
        subtitle: 'Tune print defaults and review the environment details for this desktop application.',
        actions: (context) => [],
      );
    case AppRoutes.dashboard:
    default:
      return (
        title: 'Admissions Control Center',
        subtitle: 'Monitor student readiness, template health, and print workflow from one unified desktop.',
        actions: (context) => [],
      );
  }
}
