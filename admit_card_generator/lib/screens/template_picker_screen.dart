import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/student_provider.dart';
import '../providers/template_provider.dart';
import '../templates/template_base.dart';
import '../utils/app_routes.dart';
import '../widgets/app_shell.dart';

class TemplatePickerScreen extends StatelessWidget {
  const TemplatePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<StudentProvider, TemplateProvider>(
      builder: (context, studentProvider, templateProvider, _) {
        final students = studentProvider.students;
        final sampleStudent = students.isNotEmpty ? students.first : null;

        return AppShell(
          currentRoute: AppRoutes.templateEditor,
          title: 'Template Library',
          subtitle: 'Preview each admit card style before applying it to your active printing setup.',
          actions: [
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back to Editor'),
            ),
          ],
          body: ListView.separated(
            itemCount: availableTemplates.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final templateOption = availableTemplates[index];
              final selected = templateProvider.template.templateType == templateOption.id;

              return AppPanel(
                title: templateOption.name,
                subtitle: templateOption.description,
                // Wrapped so the active Chip / action button never gets
                // squeezed against a long template name on a narrower
                // desktop window.
                trailing: selected
                    ? const Chip(label: Text('Active'))
                    : ElevatedButton(
                        onPressed: () {
                          templateProvider.updateTemplateType(templateOption.id);
                          templateProvider.saveTemplate();
                          Navigator.pop(context);
                        },
                        child: const Text('Use This Template'),
                      ),
                child: sampleStudent == null
                    ? const SizedBox(
                        height: 180,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Add at least one student to preview the live admit card layout.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF62748A)),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        constraints: const BoxConstraints(maxHeight: 420),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FBFF),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFF0B56B)
                                : const Color(0xFFE2E8F0),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                padding: const EdgeInsets.all(12),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: constraints.maxWidth,
                                    ),
                                    child: templateOption.buildPreview(
                                      templateProvider.template,
                                      sampleStudent,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              );
            },
          ),
        );
      },
    );
  }
}