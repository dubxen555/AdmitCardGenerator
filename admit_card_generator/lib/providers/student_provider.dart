import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../services/database_service.dart';

class StudentProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Student> _students = [];
  List<String> _classes = [];
  bool _isLoading = false;

  List<Student> get students => _students;
  List<String> get classes => _classes;
  bool get isLoading => _isLoading;

  Future<void> loadStudents() async {
    _isLoading = true;
    notifyListeners();
    _students = await _db.getStudents();
    _classes = await _db.getDistinctClasses();
    _isLoading = false;
    notifyListeners();
  }

  Future<List<Student>> getStudentsByClass(String studentClass) async {
    return await _db.getStudentsByClass(studentClass);
  }

  Future<void> addStudent(Student student) async {
    await _db.insertStudent(student);
    await loadStudents();
  }

  Future<void> updateStudent(Student student) async {
    await _db.updateStudent(student);
    await loadStudents();
  }

  Future<void> deleteStudent(int id) async {
    await _db.deleteStudent(id);
    await loadStudents();
  }

  Future<int> importStudents(List<Student> students) async {
    final count = await _db.importStudents(students);
    await loadStudents();
    return count;
  }

  Future<int> getStudentCount() async {
    return await _db.getStudentCount();
  }
}
