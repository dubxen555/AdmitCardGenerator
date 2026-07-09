class AdmitCardTemplate {
  String schoolName;
  String schoolAddress;
  String examinationName;
  String academicYear;
  String examCenter;
  String instructions;
  String signatureLabel1;
  String signatureLabel2;
  String? logoPath;
  List<SubjectEntry> subjects;
  bool showPhoto;
  bool showDob;
  bool showParentName;
  int templateType;

  AdmitCardTemplate({
    this.schoolName = '',
    this.schoolAddress = '',
    this.examinationName = '',
    this.academicYear = '',
    this.examCenter = '',
    this.instructions = '',
    this.signatureLabel1 = 'Principal',
    this.signatureLabel2 = 'Class Teacher',
    this.logoPath,
    this.subjects = const [],
    this.showPhoto = true,
    this.showDob = true,
    this.showParentName = true,
    this.templateType = 0,
  });

  String get templateName {
    switch (templateType) {
      case 0: return 'Classic';
      case 1: return 'Modern';
      case 2: return 'Minimal';
      default: return 'Classic';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'schoolName': schoolName,
      'schoolAddress': schoolAddress,
      'examinationName': examinationName,
      'academicYear': academicYear,
      'examCenter': examCenter,
      'instructions': instructions,
      'signatureLabel1': signatureLabel1,
      'signatureLabel2': signatureLabel2,
      'logoPath': logoPath,
      'subjects': subjects.map((s) => s.toMap()).toList(),
      'showPhoto': showPhoto,
      'showDob': showDob,
      'showParentName': showParentName,
      'templateType': templateType,
    };
  }

  factory AdmitCardTemplate.fromMap(Map<String, dynamic> map) {
    return AdmitCardTemplate(
      schoolName: map['schoolName'] as String? ?? '',
      schoolAddress: map['schoolAddress'] as String? ?? '',
      examinationName: map['examinationName'] as String? ?? '',
      academicYear: map['academicYear'] as String? ?? '',
      examCenter: map['examCenter'] as String? ?? '',
      instructions: map['instructions'] as String? ?? '',
      signatureLabel1: map['signatureLabel1'] as String? ?? 'Principal',
      signatureLabel2: map['signatureLabel2'] as String? ?? 'Class Teacher',
      logoPath: map['logoPath'] as String?,
      subjects: (map['subjects'] as List<dynamic>?)
              ?.map((s) => SubjectEntry.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
      showPhoto: map['showPhoto'] as bool? ?? true,
      showDob: map['showDob'] as bool? ?? true,
      showParentName: map['showParentName'] as bool? ?? true,
      templateType: map['templateType'] as int? ?? 0,
    );
  }

  AdmitCardTemplate copy() {
    return AdmitCardTemplate(
      schoolName: schoolName,
      schoolAddress: schoolAddress,
      examinationName: examinationName,
      academicYear: academicYear,
      examCenter: examCenter,
      instructions: instructions,
      signatureLabel1: signatureLabel1,
      signatureLabel2: signatureLabel2,
      logoPath: logoPath,
      subjects: subjects.map((s) => s.copy()).toList(),
      showPhoto: showPhoto,
      showDob: showDob,
      showParentName: showParentName,
      templateType: templateType,
    );
  }
}

class SubjectEntry {
  String name;
  String date;
  String time;

  SubjectEntry({
    this.name = '',
    this.date = '',
    this.time = '',
  });

  Map<String, dynamic> toMap() {
    return {'name': name, 'date': date, 'time': time};
  }

  factory SubjectEntry.fromMap(Map<String, dynamic> map) {
    return SubjectEntry(
      name: map['name'] as String? ?? '',
      date: map['date'] as String? ?? '',
      time: map['time'] as String? ?? '',
    );
  }

  SubjectEntry copy() {
    return SubjectEntry(name: name, date: date, time: time);
  }
}
