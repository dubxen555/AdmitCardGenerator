class SubjectsTable {
  static const String tableName = 'subjects';

  static const String createSql = '''
    CREATE TABLE $tableName(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      templateId INTEGER NOT NULL DEFAULT 1,
      name TEXT NOT NULL DEFAULT '',
      date TEXT NOT NULL DEFAULT '',
      time TEXT NOT NULL DEFAULT '',
      FOREIGN KEY (templateId) REFERENCES template(id) ON DELETE CASCADE
    )
  ''';
}
