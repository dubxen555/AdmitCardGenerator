class Student {
  final int? id;
  final String name;
  final String rollNumber;
  final String studentClass;
  final String section;
  final String registrationNumber;
  final String? dateOfBirth;
  final String? parentName;
  final String? photoPath;

  Student({
    this.id,
    required this.name,
    required this.rollNumber,
    required this.studentClass,
    required this.section,
    required this.registrationNumber,
    this.dateOfBirth,
    this.parentName,
    this.photoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'studentClass': studentClass,
      'section': section,
      'registrationNumber': registrationNumber,
      'dateOfBirth': dateOfBirth,
      'parentName': parentName,
      'photoPath': photoPath,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      name: map['name'] as String,
      rollNumber: map['rollNumber'] as String,
      studentClass: map['studentClass'] as String,
      section: map['section'] as String,
      registrationNumber: map['registrationNumber'] as String,
      dateOfBirth: map['dateOfBirth'] as String?,
      parentName: map['parentName'] as String?,
      photoPath: map['photoPath'] as String?,
    );
  }

  Student copyWith({
    int? id,
    String? name,
    String? rollNumber,
    String? studentClass,
    String? section,
    String? registrationNumber,
    String? dateOfBirth,
    String? parentName,
    String? photoPath,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      studentClass: studentClass ?? this.studentClass,
      section: section ?? this.section,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      parentName: parentName ?? this.parentName,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
