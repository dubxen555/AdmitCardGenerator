import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import '../models/student.dart';

class CsvService {
  Future<List<Student>> pickAndParseCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result == null || result.files.single.path == null) {
      return [];
    }

    final file = File(result.files.single.path!);
    final csvString = await file.readAsString();
    return parseCsvString(csvString);
  }

  List<Student> parseCsvString(String csvString) {
    final rows = const CsvToListConverter().convert(csvString);
    if (rows.isEmpty) return [];

    final headers = rows[0].map((e) => e.toString().trim().toLowerCase()).toList();
    final students = <Student>[];

    final nameIdx = _indexOf(headers, ['name', 'student name', 'student_name']);
    final rollIdx = _indexOf(headers, ['roll number', 'rollnumber', 'roll_no', 'roll']);
    final classIdx = _indexOf(headers, ['class', 'student class', 'student_class', 'grade']);
    final sectionIdx = _indexOf(headers, ['section']);
    final regIdx = _indexOf(headers, ['registration number', 'registrationnumber', 'reg_no', 'registration']);
    final dobIdx = _indexOf(headers, ['date of birth', 'dateofbirth', 'dob']);
    final parentIdx = _indexOf(headers, ['parent name', 'parentname', 'parent', 'guardian']);

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 3) continue;

      students.add(Student(
        name: nameIdx != -1 ? row[nameIdx].toString().trim() : '',
        rollNumber: rollIdx != -1 ? row[rollIdx].toString().trim() : '',
        studentClass: classIdx != -1 ? row[classIdx].toString().trim() : '',
        section: sectionIdx != -1 ? row[sectionIdx].toString().trim() : '',
        registrationNumber: regIdx != -1 ? row[regIdx].toString().trim() : '',
        dateOfBirth: dobIdx != -1 ? row[dobIdx].toString().trim() : null,
        parentName: parentIdx != -1 ? row[parentIdx].toString().trim() : null,
      ));
    }

    return students;
  }

  int _indexOf(List<String> headers, List<String> possibleNames) {
    for (final name in possibleNames) {
      final idx = headers.indexOf(name);
      if (idx != -1) return idx;
    }
    return -1;
  }
}
