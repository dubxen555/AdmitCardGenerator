import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/template_provider.dart';

class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({super.key});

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = context.read<TemplateProvider>().template;
      _nameController.text = t.schoolName;
      _addressController.text = t.schoolAddress;
      _examController.text = t.examinationName;
      _yearController.text = t.academicYear;
      _centerController.text = t.examCenter;
      _instController.text = t.instructions;
      _sig1Controller.text = t.signatureLabel1;
      _sig2Controller.text = t.signatureLabel2;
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
    super.dispose();
  }

  void _onChanged() {
    final tp = context.read<TemplateProvider>();
    tp.updateSchoolName(_nameController.text);
    tp.updateSchoolAddress(_addressController.text);
    tp.updateExaminationName(_examController.text);
    tp.updateAcademicYear(_yearController.text);
    tp.updateExamCenter(_centerController.text);
    tp.updateInstructions(_instController.text);
    tp.updateSignatureLabel1(_sig1Controller.text);
    tp.updateSignatureLabel2(_sig2Controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Template Editor'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Save Template',
            onPressed: () {
              _onChanged();
              context.read<TemplateProvider>().saveTemplate();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Template saved')),
              );
            },
          ),
        ],
      ),
      body: Consumer<TemplateProvider>(
        builder: (context, tp, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('School Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'School Name', border: OutlineInputBorder()),
                  onChanged: (_) => _onChanged(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'School Address', border: OutlineInputBorder()),
                  maxLines: 2,
                  onChanged: (_) => _onChanged(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _examController,
                        decoration: const InputDecoration(labelText: 'Examination Name', border: OutlineInputBorder()),
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _yearController,
                        decoration: const InputDecoration(labelText: 'Academic Year', border: OutlineInputBorder()),
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _centerController,
                  decoration: const InputDecoration(labelText: 'Exam Center', border: OutlineInputBorder()),
                  onChanged: (_) => _onChanged(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _instController,
                  decoration: const InputDecoration(
                    labelText: 'Instructions',
                    border: OutlineInputBorder(),
                    hintText: 'e.g. Bring your own stationery',
                  ),
                  maxLines: 2,
                  onChanged: (_) => _onChanged(),
                ),
                const SizedBox(height: 16),
                const Text('Signature Areas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _sig1Controller,
                        decoration: const InputDecoration(labelText: 'Signature 1', border: OutlineInputBorder()),
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _sig2Controller,
                        decoration: const InputDecoration(labelText: 'Signature 2', border: OutlineInputBorder()),
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Show: '),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Photo'),
                      selected: tp.template.showPhoto,
                      onSelected: (v) => tp.toggleShowPhoto(v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('DOB'),
                      selected: tp.template.showDob,
                      onSelected: (v) => tp.toggleShowDob(v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Parent'),
                      selected: tp.template.showParentName,
                      onSelected: (v) => tp.toggleShowParentName(v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Subjects & Exam Dates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...List.generate(tp.template.subjects.length, (i) {
                  final subject = tp.template.subjects[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(labelText: 'Subject', border: OutlineInputBorder()),
                              controller: TextEditingController(text: subject.name),
                              onChanged: (v) {
                                subject.name = v;
                                tp.updateSubject(i, subject);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(labelText: 'Date', border: OutlineInputBorder()),
                              controller: TextEditingController(text: subject.date),
                              onChanged: (v) {
                                subject.date = v;
                                tp.updateSubject(i, subject);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(labelText: 'Time', border: OutlineInputBorder()),
                              controller: TextEditingController(text: subject.time),
                              onChanged: (v) {
                                subject.time = v;
                                tp.updateSubject(i, subject);
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => tp.removeSubject(i),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () => tp.addSubject(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Subject'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
