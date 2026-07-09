import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

import '../models/student.dart';

class XlsxService {
  static const List<String> templateHeaders = [
    'name',
    'roll number',
    'class',
    'section',
    'registration number',
    'date of birth',
    'parent name',
  ];

  Future<XlsxImportPreview?> pickAndPreviewWorkbook() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    final file = File(result.files.single.path!);
    final bytes = await file.readAsBytes();
    return parseWorkbookBytes(
      bytes,
      sourcePath: result.files.single.path,
      sourceName: result.files.single.name,
    );
  }

  Future<String?> saveTemplateWorkbook() async {
    final targetPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Excel Template',
      fileName: 'student_import_template.xlsx',
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (targetPath == null) {
      return null;
    }

    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    final sheetName = defaultSheet ?? 'Sheet1';
    if (sheetName != 'Students') {
      excel.rename(sheetName, 'Students');
    }
    final sheet = excel['Students'];

    sheet.appendRow(templateHeaders.map(TextCellValue.new).toList());
    sheet.appendRow([
      TextCellValue('Aarav Sharma'),
      TextCellValue('25'),
      TextCellValue('10'),
      TextCellValue('A'),
      TextCellValue('REG-1001'),
      TextCellValue('2008-04-12'),
      TextCellValue('Sunita Sharma'),
    ]);
    sheet.appendRow([
      TextCellValue('Diya Patel'),
      TextCellValue('26'),
      TextCellValue('10'),
      TextCellValue('A'),
      TextCellValue('REG-1002'),
      TextCellValue('2008-09-03'),
      TextCellValue('Rakesh Patel'),
    ]);

    final bytes = excel.save(fileName: 'student_import_template.xlsx');
    if (bytes == null) {
      return null;
    }

    await File(targetPath).writeAsBytes(bytes, flush: true);
    return targetPath;
  }

  XlsxImportPreview parseWorkbookBytes(
    List<int> bytes, {
    String? sourcePath,
    String? sourceName,
  }) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      return XlsxImportPreview(
        sourcePath: sourcePath,
        sourceName: sourceName,
        validRows: const [],
        invalidRows: const [
          XlsxImportIssue(
            rowNumber: 0,
            values: {},
            reason: 'The workbook does not contain any sheets.',
          ),
        ],
      );
    }

    final table = excel.tables.values.first;
    final rows = table.rows;

    if (rows.isEmpty) {
      return XlsxImportPreview(
        sourcePath: sourcePath,
        sourceName: sourceName,
        validRows: const [],
        invalidRows: const [
          XlsxImportIssue(
            rowNumber: 0,
            values: {},
            reason: 'The workbook is empty.',
          ),
        ],
      );
    }

    final headers = rows.first
        .map(_cellToText)
        .map((e) => e.trim().toLowerCase())
        .toList();
    final nameIdx = _indexOf(headers, ['name', 'student name', 'student_name']);
    final rollIdx = _indexOf(headers, [
      'roll number',
      'rollnumber',
      'roll_no',
      'roll',
    ]);
    final classIdx = _indexOf(headers, [
      'class',
      'student class',
      'student_class',
      'grade',
    ]);
    final sectionIdx = _indexOf(headers, ['section']);
    final regIdx = _indexOf(headers, [
      'registration number',
      'registrationnumber',
      'reg_no',
      'registration',
    ]);
    final dobIdx = _indexOf(headers, ['date of birth', 'dateofbirth', 'dob']);
    final parentIdx = _indexOf(headers, [
      'parent name',
      'parentname',
      'parent',
      'guardian',
    ]);

    final missingHeaders = <String>[
      if (nameIdx == -1) 'name',
      if (rollIdx == -1) 'roll number',
      if (classIdx == -1) 'class',
      if (sectionIdx == -1) 'section',
      if (regIdx == -1) 'registration number',
    ];

    if (missingHeaders.isNotEmpty) {
      return XlsxImportPreview(
        sourcePath: sourcePath,
        sourceName: sourceName,
        validRows: const [],
        invalidRows: [
          XlsxImportIssue(
            rowNumber: 0,
            values: {for (final header in headers) header: header},
            reason: 'Missing required columns: ${missingHeaders.join(', ')}.',
          ),
        ],
      );
    }

    final validRows = <XlsxImportRow>[];
    final invalidRows = <XlsxImportIssue>[];

    for (var i = 1; i < rows.length; i++) {
      final rawRow = rows[i];
      final rowNumber = i + 1;
      final row = List<String>.generate(
        headers.length,
        (index) =>
            index < rawRow.length ? _cellToText(rawRow[index]).trim() : '',
      );

      if (row.every((value) => value.isEmpty)) {
        continue;
      }

      final values = <String, String>{
        for (var j = 0; j < headers.length; j++) headers[j]: row[j],
      };

      final name = row[nameIdx];
      final rollNumber = row[rollIdx];
      final studentClass = row[classIdx];
      final section = row[sectionIdx];
      final registrationNumber = row[regIdx];
      final dateOfBirth = dobIdx != -1 ? row[dobIdx] : '';
      final parentName = parentIdx != -1 ? row[parentIdx] : '';

      final failures = <String>[
        if (name.isEmpty) 'Student name is required',
        if (rollNumber.isEmpty) 'Roll number is required',
        if (studentClass.isEmpty) 'Class is required',
        if (section.isEmpty) 'Section is required',
        if (registrationNumber.isEmpty) 'Registration number is required',
      ];

      if (failures.isNotEmpty) {
        invalidRows.add(
          XlsxImportIssue(
            rowNumber: rowNumber,
            values: values,
            reason: failures.join(' • '),
          ),
        );
        continue;
      }

      validRows.add(
        XlsxImportRow(
          rowNumber: rowNumber,
          values: values,
          student: Student(
            name: name,
            rollNumber: rollNumber,
            studentClass: studentClass,
            section: section,
            registrationNumber: registrationNumber,
            dateOfBirth: dateOfBirth.isEmpty ? null : dateOfBirth,
            parentName: parentName.isEmpty ? null : parentName,
          ),
        ),
      );
    }

    if (validRows.isEmpty && invalidRows.isEmpty) {
      invalidRows.add(
        const XlsxImportIssue(
          rowNumber: 0,
          values: {},
          reason: 'No usable rows were found in the workbook.',
        ),
      );
    }

    return XlsxImportPreview(
      sourcePath: sourcePath,
      sourceName: sourceName,
      validRows: validRows,
      invalidRows: invalidRows,
    );
  }

  String _cellToText(Data? cell) {
    final value = cell?.value;
    if (value == null) return '';

    return switch (value) {
      TextCellValue() => value.value.text ?? '',
      IntCellValue() => value.value.toString(),
      DoubleCellValue() => value.value.toString(),
      BoolCellValue() => value.value.toString(),
      DateCellValue() =>
        '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}',
      DateTimeCellValue() =>
        '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
      TimeCellValue() =>
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
      FormulaCellValue() => value.formula,
    };
  }

  int _indexOf(List<String> headers, List<String> possibleNames) {
    for (final name in possibleNames) {
      final idx = headers.indexOf(name);
      if (idx != -1) return idx;
    }
    return -1;
  }
}

class XlsxImportPreview {
  const XlsxImportPreview({
    required this.sourcePath,
    required this.sourceName,
    required this.validRows,
    required this.invalidRows,
  });

  final String? sourcePath;
  final String? sourceName;
  final List<XlsxImportRow> validRows;
  final List<XlsxImportIssue> invalidRows;

  bool get hasValidRows => validRows.isNotEmpty;
  bool get hasErrors => invalidRows.isNotEmpty;
}

class XlsxImportRow {
  const XlsxImportRow({
    required this.rowNumber,
    required this.values,
    required this.student,
  });

  final int rowNumber;
  final Map<String, String> values;
  final Student student;
}

class XlsxImportIssue {
  const XlsxImportIssue({
    required this.rowNumber,
    required this.values,
    required this.reason,
  });

  final int rowNumber;
  final Map<String, String> values;
  final String reason;
}
