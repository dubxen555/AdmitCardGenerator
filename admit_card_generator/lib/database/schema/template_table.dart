class TemplateTable {
  static const String tableName = 'template';

  static const String createSql = '''
    CREATE TABLE $tableName(
      id INTEGER PRIMARY KEY DEFAULT 1,
      schoolName TEXT NOT NULL DEFAULT '',
      schoolAddress TEXT NOT NULL DEFAULT '',
      examinationName TEXT NOT NULL DEFAULT '',
      academicYear TEXT NOT NULL DEFAULT '',
      examCenter TEXT NOT NULL DEFAULT '',
      instructions TEXT NOT NULL DEFAULT '',
      signatureLabel1 TEXT NOT NULL DEFAULT 'Principal',
      signatureLabel2 TEXT NOT NULL DEFAULT 'Class Teacher',
      logoPath TEXT,
      showPhoto INTEGER NOT NULL DEFAULT 1,
      showDob INTEGER NOT NULL DEFAULT 1,
      showParentName INTEGER NOT NULL DEFAULT 1,
      templateType INTEGER NOT NULL DEFAULT 0
    )
  ''';
}
