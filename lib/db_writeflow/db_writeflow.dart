import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'data.dart';
import 'db_writeflow_entity.dart';

const _uuid = Uuid();

class WriteflowDatabase extends GetxService {
  static Database? _database;

  static const String _databaseName = 'writeflow.db';
  static const int _databaseVersion = 2;

  static const String _tableBooks = 'books';
  static const String _tableChapters = 'chapters';
  static const String _tableWritingRecords = 'writing_records';
  static const String _tableSettingCategories = 'setting_categories';
  static const String _tableInspirations = 'inspirations';
  static const String _tableChapterSearch = 'chapter_search';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );

    await _ensureSnapshotsTableExists(db);

    return db;
  }

  Future<void> _ensureSnapshotsTableExists(Database db) async {
    try {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='chapter_snapshots'",
      );

      if (result.isEmpty) {
        await db.execute(WriteflowDatabaseSchema.createChapterSnapshotTable);
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_chapter_snapshot_chapter 
          ON chapter_snapshots(chapter_id, timestamp DESC)
        ''');
      }
    } catch (e) {}
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    for (String statement in WriteflowDatabaseSchema.createTableStatements) {
      await db.execute(statement);
    }

    try {
      await db.execute(WriteflowDatabaseSchema.createChapterSearchTable);
    } catch (e) {}

    for (String indexStatement
        in WriteflowDatabaseSchema.createIndexStatements) {
      List<String> statements = indexStatement
          .split(';')
          .where((s) => s.trim().isNotEmpty)
          .toList();
      for (String statement in statements) {
        await db.execute(statement.trim());
      }
    }

    for (Map<String, dynamic> category
        in WriteflowDatabaseSchema.defaultSettingCategories) {
      await db.insert(_tableSettingCategories, category);
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    try {
      List<String> statements = WriteflowDatabaseSchema.getUpgradeStatements(
        oldVersion,
        newVersion,
      );
      for (String statement in statements) {
        await db.execute(statement);
      }
    } catch (e) {}
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<bool> deleteAllData() async {
    try {
      final db = await database;

      await db.execute('PRAGMA foreign_keys = OFF');

      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'android_%'",
      );

      for (final table in tables) {
        final tableName = table['name'] as String;
        await db.delete(tableName);
      }

      await db.execute('PRAGMA foreign_keys = ON');

      for (Map<String, dynamic> category
          in WriteflowDatabaseSchema.defaultSettingCategories) {
        await db.insert(_tableSettingCategories, category);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Book?> createBook({
    required String name,
    String? author,
    String? cover,
  }) async {
    try {
      final book = Book(
        id: _uuid.v4(),
        name: name,
        author: author,
        cover: cover,
        createTime: DateTime.now(),
        updateTime: DateTime.now(),
      );

      final db = await database;
      await db.insert(_tableBooks, book.toMap());
      return book;
    } catch (e) {
      return null;
    }
  }

  Future<Book?> getBook(String id) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableBooks,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (results.isEmpty) return null;
      return Book.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  Future<List<Book>> getAllBooks() async {
    try {
      final db = await database;
      final results = await db.query(_tableBooks, orderBy: 'update_time DESC');
      return results.map((map) => Book.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateBook(Book book) async {
    try {
      final db = await database;
      final count = await db.update(
        _tableBooks,
        book.copyWith(updateTime: DateTime.now()).toMap(),
        where: 'id = ?',
        whereArgs: [book.id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteBook(String id) async {
    try {
      final db = await database;
      final count = await db.delete(
        _tableBooks,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<List<Book>> searchBooks(String keyword) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableBooks,
        where: 'name LIKE ?',
        whereArgs: ['%$keyword%'],
        orderBy: 'update_time DESC',
      );
      return results.map((map) => Book.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Chapter?> createChapter({
    required String bookId,
    required String title,
    String? content,
    String? outline,
    required int sortOrder,
    int? wordGoal,
  }) async {
    try {
      final chapter = Chapter(
        id: _uuid.v4(),
        bookId: bookId,
        title: title,
        content: content ?? '',
        outline: outline,
        wordCount: _countWords(content ?? ''),
        outlineCount: _countWords(outline ?? ''),
        sortOrder: sortOrder,
        wordGoal: wordGoal,
        createTime: DateTime.now(),
        updateTime: DateTime.now(),
      );

      final db = await database;
      await db.insert(_tableChapters, chapter.toMap());
      await _rebuildChapterSearchIndex(chapter);
      await _updateBookStatistics(bookId);
      return chapter;
    } catch (e) {
      return null;
    }
  }

  Future<Chapter?> getChapter(String id) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableChapters,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (results.isEmpty) return null;
      return Chapter.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  Future<List<Chapter>> getChaptersByBook(String bookId) async {
    try {
      final db = await database;
      final results = await db.query(
        _tableChapters,
        where: 'book_id = ?',
        whereArgs: [bookId],
        orderBy: 'sort_order ASC',
      );
      return results.map((map) => Chapter.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateChapter(Chapter chapter) async {
    try {
      final updatedChapter = chapter.copyWith(
        wordCount: _countWords(chapter.content),
        outlineCount: _countWords(chapter.outline ?? ''),
        updateTime: DateTime.now(),
      );

      final db = await database;
      final count = await db.update(
        _tableChapters,
        updatedChapter.toMap(),
        where: 'id = ?',
        whereArgs: [chapter.id],
      );

      await _rebuildChapterSearchIndex(updatedChapter);
      await _updateBookStatistics(chapter.bookId);
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteChapter(String id) async {
    try {
      final chapter = await getChapter(id);
      if (chapter == null) return false;

      final db = await database;
      final count = await db.delete(
        _tableChapters,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (count > 0) {
        await _updateBookStatistics(chapter.bookId);
      }
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateChapterOrders(List<Chapter> chapters) async {
    try {
      final db = await database;
      final batch = db.batch();

      for (int i = 0; i < chapters.length; i++) {
        batch.update(
          _tableChapters,
          {'sort_order': i},
          where: 'id = ?',
          whereArgs: [chapters[i].id],
        );
      }

      await batch.commit(noResult: true);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> searchChapters(
    String keyword, {
    String? bookId,
    int? limit,
  }) async {
    try {
      final db = await database;

      String sql = '''
        SELECT 
          cs.chapter_id,
          c.title,
          c.book_id,
          snippet(cs, -1, '<mark>', '</mark>', '...', 64) as snippet,
          rank
        FROM chapter_search cs
        INNER JOIN chapters c ON cs.chapter_id = c.id
        WHERE chapter_search MATCH ?
      ''';

      List<dynamic> args = [keyword];

      if (bookId != null) {
        sql += ' AND c.book_id = ?';
        args.add(bookId);
      }

      sql += ' ORDER BY rank';

      if (limit != null) {
        sql += ' LIMIT ?';
        args.add(limit);
      }

      return await db.rawQuery(sql, args);
    } catch (e) {
      try {
        final db = await database;
        String sql = '''
          SELECT 
            c.id as chapter_id,
            c.title,
            c.book_id,
            c.content as snippet
          FROM chapters c
          WHERE (c.title LIKE ? OR c.content LIKE ? OR c.outline LIKE ?)
        ''';

        List<dynamic> args = ['%$keyword%', '%$keyword%', '%$keyword%'];

        if (bookId != null) {
          sql += ' AND c.book_id = ?';
          args.add(bookId);
        }

        sql += ' ORDER BY c.update_time DESC';

        if (limit != null) {
          sql += ' LIMIT ?';
          args.add(limit);
        }

        return await db.rawQuery(sql, args);
      } catch (e2) {
        return [];
      }
    }
  }

  Future<SettingCategory?> createSettingCategory({
    required String name,
    String? color,
  }) async {
    try {
      final db = await database;

      final category = SettingCategory(
        id: _uuid.v4(),
        name: name,
        color: color,
      );

      await db.insert(_tableSettingCategories, category.toMap());
      return category;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteSettingCategory(String id) async {
    try {
      final db = await database;
      final result = await db.delete(
        _tableSettingCategories,
        where: 'id = ?',
        whereArgs: [id],
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  Future<Setting?> createSetting({
    required String bookId,
    required String categoryId,
    required String name,
    String? content,
  }) async {
    try {
      final db = await database;

      final setting = Setting(
        id: _uuid.v4(),
        bookId: bookId,
        categoryId: categoryId,
        name: name,
        content: content,
        createTime: DateTime.now(),
        updateTime: DateTime.now(),
      );

      await db.insert('settings', setting.toMap());
      return setting;
    } catch (e) {
      return null;
    }
  }

  Future<Setting?> getSetting(String id) async {
    try {
      final db = await database;
      final results = await db.query(
        'settings',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (results.isEmpty) return null;
      return Setting.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  Future<List<Setting>> getSettingsByBook(String bookId) async {
    try {
      final db = await database;
      final results = await db.query(
        'settings',
        where: 'book_id = ?',
        whereArgs: [bookId],
        orderBy: 'category_id, create_time DESC',
      );
      return results.map((map) => Setting.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Setting>> getSettingsByCategory(
    String bookId,
    String categoryId,
  ) async {
    try {
      final db = await database;
      final results = await db.query(
        'settings',
        where: 'book_id = ? AND category_id = ?',
        whereArgs: [bookId, categoryId],
        orderBy: 'create_time DESC',
      );
      return results.map((map) => Setting.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateSetting(Setting setting) async {
    try {
      final db = await database;
      final count = await db.update(
        'settings',
        setting.copyWith(updateTime: DateTime.now()).toMap(),
        where: 'id = ?',
        whereArgs: [setting.id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSetting(String id) async {
    try {
      final db = await database;
      final count = await db.delete(
        'settings',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<List<SettingCategory>> getAllSettingCategories() async {
    try {
      final db = await database;
      final results = await db.query(_tableSettingCategories);
      return results.map((map) => SettingCategory.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Inspiration?> createInspiration({
    String? bookId,
    required String content,
    List<String>? tags,
  }) async {
    try {
      final inspiration = Inspiration(
        id: _uuid.v4(),
        bookId: bookId,
        content: content,
        tags: tags?.join(','),
        createTime: DateTime.now(),
        updateTime: DateTime.now(),
      );

      final db = await database;
      await db.insert(_tableInspirations, inspiration.toMap());
      return inspiration;
    } catch (e) {
      return null;
    }
  }

  Future<List<Inspiration>> getInspirations({String? bookId}) async {
    try {
      final db = await database;
      String? where;
      List<dynamic>? whereArgs;

      if (bookId != null) {
        where = 'book_id = ?';
        whereArgs = [bookId];
      }

      final results = await db.query(
        _tableInspirations,
        where: where,
        whereArgs: whereArgs,
        orderBy: 'create_time DESC',
      );
      return results.map((map) => Inspiration.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> updateInspiration(Inspiration inspiration) async {
    try {
      final db = await database;
      final count = await db.update(
        _tableInspirations,
        inspiration.copyWith(updateTime: DateTime.now()).toMap(),
        where: 'id = ?',
        whereArgs: [inspiration.id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteInspiration(String id) async {
    try {
      final db = await database;
      final count = await db.delete(
        _tableInspirations,
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<void> addOrUpdateWritingRecord({
    required String date,
    String? bookId,
    required int wordCount,
    required int duration,
    List<String>? chapterIds,
    List<String>? timeSlots,
  }) async {
    try {
      final db = await database;
      final existing = await db.query(
        _tableWritingRecords,
        where: 'date = ? AND book_id ${bookId == null ? 'IS NULL' : '= ?'}',
        whereArgs: bookId == null ? [date] : [date, bookId],
      );

      final record = WritingRecord(
        id: existing.isEmpty ? _uuid.v4() : existing.first['id'] as String,
        date: date,
        bookId: bookId,
        wordCount: existing.isEmpty
            ? wordCount
            : (existing.first['word_count'] as int) + wordCount,
        duration: existing.isEmpty
            ? duration
            : (existing.first['duration'] as int) + duration,
        chapters: chapterIds?.join(','),
        timeSlots: timeSlots?.join(','),
        createdAt: existing.isEmpty
            ? DateTime.now()
            : DateTime.parse(existing.first['created_at'] as String),
      );

      await db.insert(
        _tableWritingRecords,
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {}
  }

  Future<List<WritingRecord>> getWritingRecords({
    String? bookId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final db = await database;

      String where = '';
      List<dynamic> whereArgs = [];

      if (bookId != null) {
        where = 'book_id = ?';
        whereArgs.add(bookId);
      }

      if (startDate != null) {
        if (where.isNotEmpty) where += ' AND ';
        where += 'date >= ?';
        whereArgs.add(startDate);
      }

      if (endDate != null) {
        if (where.isNotEmpty) where += ' AND ';
        where += 'date <= ?';
        whereArgs.add(endDate);
      }

      final results = await db.query(
        _tableWritingRecords,
        where: where.isEmpty ? null : where,
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
        orderBy: 'date DESC',
      );

      return results.map((map) => WritingRecord.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<int> getContinuousWritingDays({String? bookId}) async {
    try {
      final db = await database;

      String sql = '''
        SELECT date
        FROM writing_records
        WHERE word_count > 0
      ''';

      List<dynamic> args = [];

      if (bookId != null) {
        sql += ' AND book_id = ?';
        args.add(bookId);
      }

      sql += ' ORDER BY date DESC';

      final results = await db.rawQuery(sql, args.isEmpty ? null : args);

      if (results.isEmpty) return 0;

      int count = 0;
      DateTime? lastDate;

      for (var row in results) {
        DateTime currentDate = DateTime.parse(row['date'] as String);

        if (lastDate == null) {
          count = 1;
          lastDate = currentDate;
        } else {
          Duration diff = lastDate.difference(currentDate);
          if (diff.inDays == 1) {
            count++;
            lastDate = currentDate;
          } else {
            break;
          }
        }
      }

      return count;
    } catch (e) {
      return 0;
    }
  }

  Future<Map<String, dynamic>> getBookStatistics(String bookId) async {
    try {
      final db = await database;

      final chapterStats = await db.rawQuery(
        '''
        SELECT 
          COUNT(*) as chapter_count,
          SUM(word_count) as total_words,
          SUM(outline_count) as total_outline_words
        FROM chapters
        WHERE book_id = ?
      ''',
        [bookId],
      );

      final inspirationStats = await db.rawQuery(
        '''
        SELECT COUNT(*) as inspiration_count
        FROM inspirations
        WHERE book_id = ?
      ''',
        [bookId],
      );

      return {
        'chapter_count': chapterStats.first['chapter_count'] ?? 0,
        'total_words': chapterStats.first['total_words'] ?? 0,
        'inspiration_count': inspirationStats.first['inspiration_count'] ?? 0,
      };
    } catch (e) {
      return {};
    }
  }

  Future<String?> createAutoSnapshot({
    required String chapterId,
    required String content,
    required int wordCount,
  }) async {
    try {
      final db = await database;
      final id = _uuid.v4();

      final snapshot = ChapterSnapshot(
        id: id,
        chapterId: chapterId,
        type: 'auto',
        fullContent: content,
        wordCount: wordCount,
        timestamp: DateTime.now(),
      );

      await db.insert('chapter_snapshots', snapshot.toMap());
      return id;
    } catch (e) {
      return null;
    }
  }

  Future<String?> createManualSnapshot({
    required String chapterId,
    required String content,
    required int wordCount,
    String? label,
  }) async {
    try {
      final db = await database;
      final id = _uuid.v4();

      final snapshot = ChapterSnapshot(
        id: id,
        chapterId: chapterId,
        type: 'manual',
        label: label,
        fullContent: content,
        wordCount: wordCount,
        timestamp: DateTime.now(),
      );

      await db.insert('chapter_snapshots', snapshot.toMap());
      return id;
    } catch (e) {
      return null;
    }
  }

  Future<List<ChapterSnapshot>> getChapterSnapshots(String chapterId) async {
    try {
      final db = await database;
      final results = await db.query(
        'chapter_snapshots',
        where: 'chapter_id = ?',
        whereArgs: [chapterId],
        orderBy: 'timestamp DESC',
      );

      return results.map((map) => ChapterSnapshot.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<ChapterSnapshot?> getSnapshot(String snapshotId) async {
    try {
      final db = await database;
      final results = await db.query(
        'chapter_snapshots',
        where: 'id = ?',
        whereArgs: [snapshotId],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return ChapterSnapshot.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteSnapshot(String snapshotId) async {
    try {
      final db = await database;
      final count = await db.delete(
        'chapter_snapshots',
        where: 'id = ?',
        whereArgs: [snapshotId],
      );
      return count > 0;
    } catch (e) {
      return false;
    }
  }

  Future<void> cleanupAutoSnapshots(
    String chapterId, {
    int keepCount = 20,
  }) async {
    try {
      final db = await database;

      final snapshots = await db.query(
        'chapter_snapshots',
        where: 'chapter_id = ? AND type = ?',
        whereArgs: [chapterId, 'auto'],
        orderBy: 'timestamp DESC',
      );

      if (snapshots.length > keepCount) {
        for (int i = keepCount; i < snapshots.length; i++) {
          await db.delete(
            'chapter_snapshots',
            where: 'id = ?',
            whereArgs: [snapshots[i]['id']],
          );
        }
      }
    } catch (e) {}
  }

  int _countWords(String text) {
    if (text.isEmpty) return 0;
    return text.replaceAll(RegExp(r'\s'), '').length;
  }

  Future<void> _rebuildChapterSearchIndex(Chapter chapter) async {
    try {
      final db = await database;
      await db.delete(
        _tableChapterSearch,
        where: 'chapter_id = ?',
        whereArgs: [chapter.id],
      );

      await db.insert(_tableChapterSearch, {
        'chapter_id': chapter.id,
        'title': chapter.title,
        'content': chapter.content,
        'outline': chapter.outline ?? '',
      });
    } catch (e) {}
  }

  Future<void> _updateBookStatistics(String bookId) async {
    try {
      final stats = await getBookStatistics(bookId);

      final db = await database;
      await db.update(
        _tableBooks,
        {
          'chapter_count': stats['chapter_count'],
          'word_count': stats['total_words'],
          'update_time': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [bookId],
      );
    } catch (e) {}
  }
}

extension InspirationCopyWith on Inspiration {
  Inspiration copyWith({
    String? id,
    String? bookId,
    String? content,
    String? tags,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Inspiration(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}
