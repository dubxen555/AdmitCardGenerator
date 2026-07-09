import 'package:flutter/foundation.dart';
import '../models/admit_card_template.dart';
import '../services/database_service.dart';

class TemplateProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  AdmitCardTemplate _template = AdmitCardTemplate();
  bool _isLoading = false;

  AdmitCardTemplate get template => _template;
  bool get isLoading => _isLoading;

  Future<void> loadTemplate() async {
    _isLoading = true;
    notifyListeners();
    final saved = await _db.getTemplate();
    if (saved != null) {
      _template = saved;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveTemplate() async {
    await _db.saveTemplate(_template);
    notifyListeners();
  }

  void updateTemplate(AdmitCardTemplate template) {
    _template = template;
    notifyListeners();
  }

  void updateSchoolName(String value) {
    _template.schoolName = value;
    notifyListeners();
  }

  void updateSchoolAddress(String value) {
    _template.schoolAddress = value;
    notifyListeners();
  }

  void updateExaminationName(String value) {
    _template.examinationName = value;
    notifyListeners();
  }

  void updateAcademicYear(String value) {
    _template.academicYear = value;
    notifyListeners();
  }

  void updateExamCenter(String value) {
    _template.examCenter = value;
    notifyListeners();
  }

  void updateInstructions(String value) {
    _template.instructions = value;
    notifyListeners();
  }

  void updateSignatureLabel1(String value) {
    _template.signatureLabel1 = value;
    notifyListeners();
  }

  void updateSignatureLabel2(String value) {
    _template.signatureLabel2 = value;
    notifyListeners();
  }

  void setLogoPath(String? path) {
    _template.logoPath = path;
    notifyListeners();
  }

  void addSubject() {
    _template.subjects = [..._template.subjects, SubjectEntry()];
    notifyListeners();
  }

  void updateSubject(int index, SubjectEntry subject) {
    if (index < _template.subjects.length) {
      final list = [..._template.subjects];
      list[index] = subject;
      _template.subjects = list;
      notifyListeners();
    }
  }

  void removeSubject(int index) {
    if (index < _template.subjects.length) {
      final list = [..._template.subjects];
      list.removeAt(index);
      _template.subjects = list;
      notifyListeners();
    }
  }

  void toggleShowPhoto(bool value) {
    _template.showPhoto = value;
    notifyListeners();
  }

  void toggleShowDob(bool value) {
    _template.showDob = value;
    notifyListeners();
  }

  void toggleShowParentName(bool value) {
    _template.showParentName = value;
    notifyListeners();
  }

  void updateTemplateType(int type) {
    _template.templateType = type;
    notifyListeners();
  }
}
