class StudentsTable {
  static const String tableName = 'students';

  static const String createSql = '''
    CREATE TABLE $tableName(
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
  ''';
}
