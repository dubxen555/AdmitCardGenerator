import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/student_provider.dart';
import '../providers/template_provider.dart';

class PhotoManagerScreen extends StatelessWidget {
  const PhotoManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Manager'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer2<StudentProvider, TemplateProvider>(
        builder: (context, sp, tp, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('School Logo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: () async {
                            final picker = ImagePicker();
                            final file = await picker.pickImage(source: ImageSource.gallery);
                            if (file != null) {
                              tp.setLogoPath(file.path);
                            }
                          },
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              border: Border.all(),
                              borderRadius: BorderRadius.circular(8),
                              image: tp.template.logoPath != null &&
                                      File(tp.template.logoPath!).existsSync()
                                  ? DecorationImage(
                                      image: FileImage(File(tp.template.logoPath!)),
                                      fit: BoxFit.contain,
                                    )
                                  : null,
                            ),
                            child: tp.template.logoPath == null
                                ? const Center(child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate, size: 32),
                                      Text('Upload Logo', style: TextStyle(fontSize: 12)),
                                    ],
                                  ))
                                : null,
                          ),
                        ),
                      ),
                      if (tp.template.logoPath != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Center(
                            child: TextButton.icon(
                              onPressed: () => tp.setLogoPath(null),
                              icon: const Icon(Icons.delete, color: Colors.red),
                              label: const Text('Remove Logo', style: TextStyle(color: Colors.red)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Student Photos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap on a student to add or update their photo.',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      ...sp.students.take(20).map((student) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: student.photoPath != null &&
                                    File(student.photoPath!).existsSync()
                                ? FileImage(File(student.photoPath!))
                                : null,
                            child: student.photoPath == null
                                ? Text(student.name[0].toUpperCase())
                                : null,
                          ),
                          title: Text(student.name),
                          subtitle: Text('${student.studentClass}-${student.section}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.camera_alt),
                            onPressed: () async {
                              final picker = ImagePicker();
                              final file = await picker.pickImage(source: ImageSource.gallery);
                              if (file != null) {
                                final updated = student.copyWith(photoPath: file.path);
                                await sp.updateStudent(updated);
                              }
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
