import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../providers/workspace_provider.dart';
import '../utils/app_routes.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.subtitle,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.headerTrailing,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 24),
  });

  final String currentRoute;
  final String title;
  final String subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final Widget? headerTrailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1180;
        final horizontalPadding = constraints.maxWidth < 1180 ? 16.0 : 22.0;
        final verticalPadding = constraints.maxWidth < 900 ? 14.0 : 18.0;

        return Scaffold(
          backgroundColor: const Color(0xFFEFF3F8),
          drawer: compact ? _ShellDrawer(currentRoute: currentRoute) : null,
          floatingActionButton: floatingActionButton,
          body: SafeArea(
            child: Row(
              children: [
                if (!compact) _ShellSidebar(currentRoute: currentRoute),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          verticalPadding,
                          horizontalPadding,
                          verticalPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ShellHeader(
                              currentRoute: currentRoute,
                              title: title,
                              subtitle: subtitle,
                              actions: actions,
                              compact: compact,
                              trailing: headerTrailing,
                            ),
                            const SizedBox(height: 16),
                            Expanded(child: body),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF102A43),
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              color: const Color(0xFF62748A),
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
                ...?trailing == null ? null : <Widget>[trailing!],
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ShellHeader extends StatelessWidget {
  const _ShellHeader({
    required this.currentRoute,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.compact,
    this.trailing,
  });

  final String currentRoute;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (compact)
          Builder(
            builder: (context) => IconButton.filledTonal(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: compact ? 640 : 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: compact ? 17 : 19,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF102A43),
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: const Color(0xFF62748A),
                    ),
              ),
            ],
          ),
        ),
        ...?trailing == null ? null : <Widget>[trailing!],
        ...actions,
      ],
    );
  }
}

class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer({required this.currentRoute});

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0E1F33),
      child: SafeArea(
        child: _ShellSidebar(currentRoute: currentRoute, compact: true),
      ),
    );
  }
}

class _ShellSidebar extends StatefulWidget {
  const _ShellSidebar({
    required this.currentRoute,
    this.compact = false,
  });

  final String currentRoute;
  final bool compact;

  @override
  State<_ShellSidebar> createState() => _ShellSidebarState();
}

class _ShellSidebarState extends State<_ShellSidebar> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final students = studentProvider.students.length;
        final subjects = templateProvider.template.subjects.length;

        return Container(
          width: widget.compact ? double.infinity : 246,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF0E1F33),
          ),
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: ListView(
              controller: _scrollController,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/admit_logo.png',
                          height: 44,
                          width: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Admit Card\nGenerator',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$students students\n$subjects subject blocks',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.68),
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Navigation',
                  style: TextStyle(
                    color: Color(0x8FFFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                _NavItem(
                  label: 'Dashboard',
                  icon: Icons.space_dashboard_rounded,
                  route: AppRoutes.dashboard,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Students',
                  icon: Icons.groups_rounded,
                  route: AppRoutes.students,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Template Studio',
                  icon: Icons.design_services_rounded,
                  route: AppRoutes.templateEditor,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Photo Center',
                  icon: Icons.photo_library_rounded,
                  route: AppRoutes.photoManager,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Preview',
                  icon: Icons.preview_rounded,
                  route: AppRoutes.preview,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Bulk Generate',
                  icon: Icons.print_rounded,
                  route: AppRoutes.bulkGenerate,
                  currentRoute: widget.currentRoute,
                ),
                _NavItem(
                  label: 'Settings',
                  icon: Icons.settings_rounded,
                  route: AppRoutes.settings,
                  currentRoute: widget.currentRoute,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16324F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Compact desktop shell with tighter spacing and independent sidebar scrolling.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.76),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.route,
    required this.currentRoute,
  });

  final String label;
  final IconData icon;
  final String route;
  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    final selected = route == currentRoute;
    final textColor = selected ? Colors.white : Colors.white.withValues(alpha: 0.78);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          if (route == currentRoute) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            return;
          }
          final navigator = Navigator.of(context);
          final workspace = context.read<WorkspaceProvider>();
          workspace.selectRoute(route);
          if (navigator.canPop()) {
            navigator.pop();
          }
        },
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? Colors.white12 : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: textColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
