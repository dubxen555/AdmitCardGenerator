import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/admit_card_template.dart';

class TemplateProvider extends ChangeNotifier {
  AdmitCardTemplate _template = AdmitCardTemplate();
  bool _isLoading = false;

  AdmitCardTemplate get template => _template;
  bool get isLoading => _isLoading;

  Future<void> loadTemplate() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('admit_card_template');
    if (data != null) {
      _template = AdmitCardTemplate.fromMap(jsonDecode(data) as Map<String, dynamic>);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveTemplate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admit_card_template', jsonEncode(_template.toMap()));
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
    _template.subjects.add(SubjectEntry());
    notifyListeners();
  }

  void updateSubject(int index, SubjectEntry subject) {
    if (index < _template.subjects.length) {
      _template.subjects[index] = subject;
      notifyListeners();
    }
  }

  void removeSubject(int index) {
    if (index < _template.subjects.length) {
      _template.subjects.removeAt(index);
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
}
