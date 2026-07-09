import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'admit_card_generator.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        rollNumber TEXT NOT NULL,
        studentClass TEXT NOT NULL,
        section TEXT NOT NULL,
        registrationNumber TEXT NOT NULL,
        dateOfBirth TEXT,
        parentName TEXT,
        photoPath TEXT
      )
    ''');
  }

  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert('students', student.toMap()..remove('id'));
  }

  Future<List<Student>> getStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'name ASC');
    return maps.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<Student>> getStudentsByClass(String studentClass) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'studentClass = ?',
      whereArgs: [studentClass],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<String>> getDistinctClasses() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT DISTINCT studentClass FROM students ORDER BY studentClass ASC',
    );
    return result.map((r) => r['studentClass'] as String).toList();
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getStudentCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> importStudents(List<Student> students) async {
    final db = await database;
    var count = 0;
    final batch = db.batch();
    for (final student in students) {
      batch.insert('students', student.toMap()..remove('id'));
      count++;
    }
    await batch.commit(noResult: true);
    return count;
  }
}
