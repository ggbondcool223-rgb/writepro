class WriteflowDatabaseSchema {
  static const int databaseVersion = 1;
  static const String databaseName = 'writeflow.db';

  static const List<String> createTableStatements = [
    createBookTable,
    createChapterTable,
    createChapterSnapshotTable,
    createWritingRecordTable,
    createSettingCategoryTable,
    createSettingTable,
    createInspirationTable,
    createNameTable,
  ];

  static const List<String> createIndexStatements = [
    createBookIndexes,
    createChapterIndexes,
    createWritingRecordIndexes,
    createSettingIndexes,
  ];

  static const String createBookTable = '''
    CREATE TABLE books (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      author TEXT,
      cover TEXT,
      chapter_count INTEGER DEFAULT 0,
      word_count INTEGER DEFAULT 0,
      create_time TEXT NOT NULL,
      update_time TEXT NOT NULL
    )
  ''';

  static const String createBookIndexes = '''
    CREATE INDEX idx_book_update_time ON books(update_time DESC);
    CREATE INDEX idx_book_create_time ON books(create_time DESC);
  ''';

  static const String createChapterTable = '''
    CREATE TABLE chapters (
      id TEXT PRIMARY KEY,
      book_id TEXT NOT NULL,
      title TEXT NOT NULL,
      content TEXT DEFAULT '',
      outline TEXT,
      word_count INTEGER DEFAULT 0,
      outline_count INTEGER DEFAULT 0,
      sort_order INTEGER NOT NULL,
      word_goal INTEGER,
      create_time TEXT NOT NULL,
      update_time TEXT NOT NULL,
      FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE
    )
  ''';

  static const String createChapterIndexes = '''
    CREATE INDEX idx_chapter_book_id ON chapters(book_id);
    CREATE INDEX idx_chapter_sort_order ON chapters(book_id, sort_order);
    CREATE INDEX idx_chapter_update_time ON chapters(update_time DESC);
  ''';

  static const String createChapterSnapshotTable = '''
    CREATE TABLE chapter_snapshots (
      id TEXT PRIMARY KEY,
      chapter_id TEXT NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('auto', 'manual')),
      label TEXT,
      diff TEXT,
      full_content TEXT,
      word_count INTEGER NOT NULL,
      timestamp TEXT NOT NULL,
      FOREIGN KEY (chapter_id) REFERENCES chapters(id) ON DELETE CASCADE
    )
  ''';

  static const String createWritingRecordTable = '''
    CREATE TABLE writing_records (
      id TEXT PRIMARY KEY,
      date TEXT NOT NULL,
      book_id TEXT,
      word_count INTEGER DEFAULT 0,
      duration INTEGER DEFAULT 0,
      chapters TEXT,
      time_slots TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE SET NULL
    )
  ''';

  static const String createWritingRecordIndexes = '''
    CREATE INDEX idx_writing_record_date ON writing_records(date DESC);
    CREATE INDEX idx_writing_record_book_date ON writing_records(book_id, date DESC);
    CREATE UNIQUE INDEX idx_writing_record_unique ON writing_records(date, book_id);
  ''';

  static const String createSettingCategoryTable = '''
    CREATE TABLE setting_categories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      color TEXT
    )
  ''';

  static const String createSettingTable = '''
    CREATE TABLE settings (
      id TEXT PRIMARY KEY,
      book_id TEXT NOT NULL,
      category_id TEXT NOT NULL,
      name TEXT NOT NULL,
      content TEXT,
      create_time TEXT NOT NULL,
      update_time TEXT NOT NULL,
      FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
      FOREIGN KEY (category_id) REFERENCES setting_categories(id) ON DELETE RESTRICT
    )
  ''';

  static const String createSettingIndexes = '''
    CREATE INDEX idx_setting_book_id ON settings(book_id);
    CREATE INDEX idx_setting_category_id ON settings(category_id);
  ''';

  static const String createInspirationTable = '''
    CREATE TABLE inspirations (
      id TEXT PRIMARY KEY,
      book_id TEXT,
      content TEXT NOT NULL,
      tags TEXT,
      create_time TEXT NOT NULL,
      update_time TEXT NOT NULL,
      FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE SET NULL
    )
  ''';

  static const String createNameTable = '''
    CREATE TABLE names (
      id TEXT PRIMARY KEY,
      type TEXT NOT NULL CHECK(type IN ('male', 'female', 'neutral')),
      culture TEXT NOT NULL CHECK(culture IN ('chinese', 'english', 'japanese', 'korean', 'place')),
      surname TEXT,
      given_name TEXT NOT NULL,
      full_name TEXT NOT NULL
    )
  ''';

  static const String createChapterSearchTable = '''
    CREATE VIRTUAL TABLE chapter_search USING fts5(
      chapter_id UNINDEXED,
      title,
      content,
      outline,
      tokenize = 'unicode61'
    )
  ''';

  static const List<Map<String, dynamic>> defaultSettingCategories = [
    {'id': 'cat_character', 'name': 'Character', 'color': '#FF6B6B'},
    {'id': 'cat_location', 'name': 'Location', 'color': '#4ECDC4'},
    {'id': 'cat_item', 'name': 'Item', 'color': '#45B7D1'},
    {'id': 'cat_organization', 'name': 'Organization', 'color': '#96CEB4'},
    {'id': 'cat_skill', 'name': 'Skill', 'color': '#FFEAA7'},
    {'id': 'cat_event', 'name': 'Event', 'color': '#DFE6E9'},
  ];

  static List<String> getUpgradeStatements(int oldVersion, int newVersion) {
    List<String> statements = [];

    if (oldVersion < 2) {
      statements.add(createChapterSnapshotTable);
      statements.add('''
        CREATE INDEX idx_chapter_snapshot_chapter 
        ON chapter_snapshots(chapter_id, timestamp DESC)
      ''');
    }

    return statements;
  }
}
