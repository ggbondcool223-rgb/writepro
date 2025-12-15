class Book {
  final String id;
  final String name;
  final String? author;
  final String? cover;
  final int chapterCount;
  final int wordCount;
  final DateTime createTime;
  final DateTime updateTime;

  Book({
    required this.id,
    required this.name,
    this.author,
    this.cover,
    this.chapterCount = 0,
    this.wordCount = 0,
    required this.createTime,
    required this.updateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'author': author,
      'cover': cover,
      'chapter_count': chapterCount,
      'word_count': wordCount,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as String,
      name: map['name'] as String,
      author: map['author'] as String?,
      cover: map['cover'] as String?,
      chapterCount: map['chapter_count'] as int? ?? 0,
      wordCount: map['word_count'] as int? ?? 0,
      createTime: DateTime.parse(map['create_time'] as String),
      updateTime: DateTime.parse(map['update_time'] as String),
    );
  }

  Book copyWith({
    String? id,
    String? name,
    String? author,
    String? cover,
    int? chapterCount,
    int? wordCount,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Book(
      id: id ?? this.id,
      name: name ?? this.name,
      author: author ?? this.author,
      cover: cover ?? this.cover,
      chapterCount: chapterCount ?? this.chapterCount,
      wordCount: wordCount ?? this.wordCount,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

class Chapter {
  final String id;
  final String bookId;
  final String title;
  final String content;
  final String? outline;
  final int wordCount;
  final int outlineCount;
  final int sortOrder;
  final int? wordGoal;
  final DateTime createTime;
  final DateTime updateTime;

  Chapter({
    required this.id,
    required this.bookId,
    required this.title,
    this.content = '',
    this.outline,
    this.wordCount = 0,
    this.outlineCount = 0,
    required this.sortOrder,
    this.wordGoal,
    required this.createTime,
    required this.updateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'title': title,
      'content': content,
      'outline': outline,
      'word_count': wordCount,
      'outline_count': outlineCount,
      'sort_order': sortOrder,
      'word_goal': wordGoal,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime.toIso8601String(),
    };
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      id: map['id'] as String,
      bookId: map['book_id'] as String,
      title: map['title'] as String,
      content: map['content'] as String? ?? '',
      outline: map['outline'] as String?,
      wordCount: map['word_count'] as int? ?? 0,
      outlineCount: map['outline_count'] as int? ?? 0,
      sortOrder: map['sort_order'] as int,
      wordGoal: map['word_goal'] as int?,
      createTime: DateTime.parse(map['create_time'] as String),
      updateTime: DateTime.parse(map['update_time'] as String),
    );
  }

  Chapter copyWith({
    String? id,
    String? bookId,
    String? volumeId,
    String? title,
    String? content,
    String? outline,
    int? wordCount,
    int? outlineCount,
    int? sortOrder,
    int? wordGoal,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Chapter(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      content: content ?? this.content,
      outline: outline ?? this.outline,
      wordCount: wordCount ?? this.wordCount,
      outlineCount: outlineCount ?? this.outlineCount,
      sortOrder: sortOrder ?? this.sortOrder,
      wordGoal: wordGoal ?? this.wordGoal,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

class ChapterSnapshot {
  final String id;
  final String chapterId;
  final String type;
  final String? label;
  final String? diff;
  final String? fullContent;
  final int wordCount;
  final DateTime timestamp;

  ChapterSnapshot({
    required this.id,
    required this.chapterId,
    required this.type,
    this.label,
    this.diff,
    this.fullContent,
    required this.wordCount,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'type': type,
      'label': label,
      'diff': diff,
      'full_content': fullContent,
      'word_count': wordCount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChapterSnapshot.fromMap(Map<String, dynamic> map) {
    return ChapterSnapshot(
      id: map['id'] as String,
      chapterId: map['chapter_id'] as String,
      type: map['type'] as String,
      label: map['label'] as String?,
      diff: map['diff'] as String?,
      fullContent: map['full_content'] as String?,
      wordCount: map['word_count'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}

class WritingRecord {
  final String id;
  final String date;
  final String? bookId;
  final int wordCount;
  final int duration;
  final String? chapters;
  final String? timeSlots;
  final DateTime createdAt;

  WritingRecord({
    required this.id,
    required this.date,
    this.bookId,
    this.wordCount = 0,
    this.duration = 0,
    this.chapters,
    this.timeSlots,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'book_id': bookId,
      'word_count': wordCount,
      'duration': duration,
      'chapters': chapters,
      'time_slots': timeSlots,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WritingRecord.fromMap(Map<String, dynamic> map) {
    return WritingRecord(
      id: map['id'] as String,
      date: map['date'] as String,
      bookId: map['book_id'] as String?,
      wordCount: map['word_count'] as int? ?? 0,
      duration: map['duration'] as int? ?? 0,
      chapters: map['chapters'] as String?,
      timeSlots: map['time_slots'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class SettingCategory {
  final String id;
  final String name;
  final String? color;

  SettingCategory({required this.id, required this.name, this.color});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'color': color};
  }

  factory SettingCategory.fromMap(Map<String, dynamic> map) {
    return SettingCategory(
      id: map['id'] as String,
      name: map['name'] as String,
      color: map['color'] as String?,
    );
  }
}

class Setting {
  final String id;
  final String bookId;
  final String categoryId;
  final String name;
  final String? content;
  final DateTime createTime;
  final DateTime updateTime;

  Setting({
    required this.id,
    required this.bookId,
    required this.categoryId,
    required this.name,
    this.content,
    required this.createTime,
    required this.updateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'category_id': categoryId,
      'name': name,
      'content': content,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime.toIso8601String(),
    };
  }

  factory Setting.fromMap(Map<String, dynamic> map) {
    return Setting(
      id: map['id'] as String,
      bookId: map['book_id'] as String,
      categoryId: map['category_id'] as String,
      name: map['name'] as String,
      content: map['content'] as String?,
      createTime: DateTime.parse(map['create_time'] as String),
      updateTime: DateTime.parse(map['update_time'] as String),
    );
  }

  Setting copyWith({
    String? id,
    String? bookId,
    String? categoryId,
    String? name,
    String? content,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return Setting(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      content: content ?? this.content,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }
}

class Inspiration {
  final String id;
  final String? bookId;
  final String content;
  final String? tags;
  final DateTime createTime;
  final DateTime updateTime;

  Inspiration({
    required this.id,
    this.bookId,
    required this.content,
    this.tags,
    required this.createTime,
    required this.updateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'content': content,
      'tags': tags,
      'create_time': createTime.toIso8601String(),
      'update_time': updateTime.toIso8601String(),
    };
  }

  factory Inspiration.fromMap(Map<String, dynamic> map) {
    return Inspiration(
      id: map['id'] as String,
      bookId: map['book_id'] as String?,
      content: map['content'] as String,
      tags: map['tags'] as String?,
      createTime: DateTime.parse(map['create_time'] as String),
      updateTime: DateTime.parse(map['update_time'] as String),
    );
  }
}

class ChapterOutline {
  final String id;
  final String chapterId;
  final int paragraphIndex;
  final String summary;
  final String type;
  final String? keywords;
  final bool isAuto;
  final DateTime createTime;

  ChapterOutline({
    required this.id,
    required this.chapterId,
    required this.paragraphIndex,
    required this.summary,
    required this.type,
    this.keywords,
    this.isAuto = true,
    required this.createTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'paragraph_index': paragraphIndex,
      'summary': summary,
      'type': type,
      'keywords': keywords,
      'is_auto': isAuto ? 1 : 0,
      'create_time': createTime.toIso8601String(),
    };
  }

  factory ChapterOutline.fromMap(Map<String, dynamic> map) {
    return ChapterOutline(
      id: map['id'] as String,
      chapterId: map['chapter_id'] as String,
      paragraphIndex: map['paragraph_index'] as int,
      summary: map['summary'] as String,
      type: map['type'] as String,
      keywords: map['keywords'] as String?,
      isAuto: (map['is_auto'] as int? ?? 1) == 1,
      createTime: DateTime.parse(map['create_time'] as String),
    );
  }
}

class Name {
  final String id;
  final String type;
  final String culture;
  final String? surname;
  final String givenName;
  final String fullName;

  Name({
    required this.id,
    required this.type,
    required this.culture,
    this.surname,
    required this.givenName,
    required this.fullName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'culture': culture,
      'surname': surname,
      'given_name': givenName,
      'full_name': fullName,
    };
  }

  factory Name.fromMap(Map<String, dynamic> map) {
    return Name(
      id: map['id'] as String,
      type: map['type'] as String,
      culture: map['culture'] as String,
      surname: map['surname'] as String?,
      givenName: map['given_name'] as String,
      fullName: map['full_name'] as String,
    );
  }
}
