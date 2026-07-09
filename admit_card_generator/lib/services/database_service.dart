import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../database/schema/students_table.dart';
import '../database/schema/template_table.dart';
import '../database/schema/subjects_table.dart';
import '../models/student.dart';
import '../models/admit_card_template.dart';

class DatabaseService {
  static const int _schemaVersion = 1;
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasePath();
    debugPrint('[DB] Path: $path');
    return await openDatabase(
      path,
      version: _schemaVersion,
      onCreate: _onCreate,
      onUpgrade: migrate,
    );
  }

  Future<String> getDatabasePath() async {
    final dbPath = await getDatabasesPath();
    return join(dbPath, 'admit_card_generator.db');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(StudentsTable.createSql);
    await db.execute(TemplateTable.createSql);
    await db.execute(SubjectsTable.createSql);
    await db.insert(TemplateTable.tableName, {
      'id': 1,
      'schoolName': '',
      'schoolAddress': '',
      'examinationName': '',
      'academicYear': '',
      'examCenter': '',
      'instructions': '',
      'signatureLabel1': 'Principal',
      'signatureLabel2': 'Class Teacher',
      'showPhoto': 1,
      'showDob': 1,
      'showParentName': 1,
      'templateType': 0,
    });
  }

  Future<void> migrate(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(TemplateTable.createSql);
      await db.execute(SubjectsTable.createSql);
      await db.insert(TemplateTable.tableName, {
        'id': 1,
        'schoolName': '',
        'schoolAddress': '',
        'examinationName': '',
        'academicYear': '',
        'examCenter': '',
        'instructions': '',
        'signatureLabel1': 'Principal',
        'signatureLabel2': 'Class Teacher',
        'showPhoto': 1,
        'showDob': 1,
        'showParentName': 1,
        'templateType': 0,
      });
    }
  }

  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(
      StudentsTable.tableName,
      student.toMap()..remove('id'),
    );
  }

  Future<List<Student>> getStudents() async {
    final db = await database;
    final maps = await db.query(StudentsTable.tableName, orderBy: 'name ASC');
    return maps.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<Student>> getStudentsByClass(String studentClass) async {
    final db = await database;
    final maps = await db.query(
      StudentsTable.tableName,
      where: 'studentClass = ?',
      whereArgs: [studentClass],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<String>> getDistinctClasses() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT studentClass FROM ${StudentsTable.tableName} ORDER BY studentClass ASC',
    );
    return result.map((r) => r['studentClass'] as String).toList();
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      StudentsTable.tableName,
      student.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      StudentsTable.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getStudentCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${StudentsTable.tableName}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> importStudents(List<Student> students) async {
    final db = await database;
    var count = 0;
    final batch = db.batch();
    for (final student in students) {
      batch.insert(StudentsTable.tableName, student.toMap()..remove('id'));
      count++;
    }
    await batch.commit(noResult: true);
    return count;
  }

  Future<AdmitCardTemplate?> getTemplate() async {
    final db = await database;
    final maps = await db.query(
      TemplateTable.tableName,
      where: 'id = 1',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final row = maps.first;
    final subjects = await db.query(
      SubjectsTable.tableName,
      where: 'templateId = 1',
    );
    return AdmitCardTemplate(
      schoolName: row['schoolName'] as String? ?? '',
      schoolAddress: row['schoolAddress'] as String? ?? '',
      examinationName: row['examinationName'] as String? ?? '',
      academicYear: row['academicYear'] as String? ?? '',
      examCenter: row['examCenter'] as String? ?? '',
      instructions: row['instructions'] as String? ?? '',
      signatureLabel1: row['signatureLabel1'] as String? ?? 'Principal',
      signatureLabel2: row['signatureLabel2'] as String? ?? 'Class Teacher',
      logoPath: row['logoPath'] as String?,
      showPhoto: (row['showPhoto'] as int?) == 1,
      showDob: (row['showDob'] as int?) == 1,
      showParentName: (row['showParentName'] as int?) == 1,
      templateType: row['templateType'] as int? ?? 0,
      subjects: subjects
          .map(
            (s) => SubjectEntry(
              name: s['name'] as String? ?? '',
              date: s['date'] as String? ?? '',
              time: s['time'] as String? ?? '',
            ),
          )
          .toList(),
    );
  }

  Future<void> saveTemplate(AdmitCardTemplate template) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(TemplateTable.tableName, {
        'schoolName': template.schoolName,
        'schoolAddress': template.schoolAddress,
        'examinationName': template.examinationName,
        'academicYear': template.academicYear,
        'examCenter': template.examCenter,
        'instructions': template.instructions,
        'signatureLabel1': template.signatureLabel1,
        'signatureLabel2': template.signatureLabel2,
        'logoPath': template.logoPath,
        'showPhoto': template.showPhoto ? 1 : 0,
        'showDob': template.showDob ? 1 : 0,
        'showParentName': template.showParentName ? 1 : 0,
        'templateType': template.templateType,
      }, where: 'id = 1');
      await txn.delete(SubjectsTable.tableName, where: 'templateId = 1');
      for (final subject in template.subjects) {
        await txn.insert(SubjectsTable.tableName, {
          'templateId': 1,
          'name': subject.name,
          'date': subject.date,
          'time': subject.time,
        });
      }
    });
  }
}
