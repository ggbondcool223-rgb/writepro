# Writeflow Database Module

统一的数据库服务模块，基于 GetX 服务架构。

## 架构说明

本模块采用简洁的单类架构，所有数据库操作集中在 `WriteflowDatabase` 服务类中：

```
db_writeflow/
├── db_writeflow.dart         # 统一数据库服务类（继承 GetxService）
├── db_writeflow_entity.dart  # 所有数据库实体定义
├── data.dart                 # 数据库表结构定义
└── README.md                 # 本文档
```

## 核心特性

- ✅ 使用 `GetxService` 实现依赖注入
- ✅ 统一的异常处理（返回 null/false/[]）
- ✅ 所有操作在单个服务类中
- ✅ 支持外键约束
- ✅ 支持全文搜索（FTS5）
- ✅ 自动统计更新
- ✅ UUID 主键

## 快速开始

### 1. 初始化数据库

在 `main.dart` 中初始化：

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化数据库服务
  await Get.putAsync(() async => WriteflowDatabase());

  runApp(const MyApp());
}
```

### 2. 使用数据库服务

在任何地方通过 GetX 获取数据库实例：

```dart
final db = Get.find<WriteflowDatabase>();

// 创建书籍
final book = await db.createBook(
  name: 'My Novel',
  author: 'Author Name',
);

// 获取所有书籍
final books = await db.getAllBooks();

// 创建章节
if (book != null) {
  final chapter = await db.createChapter(
    bookId: book.id,
    title: 'Chapter 1',
    content: 'Chapter content...',
    sortOrder: 1,
  );
}

// 搜索章节
final results = await db.searchChapters('keyword', bookId: book?.id);
```

## 主要功能模块

### 书籍管理

```dart
// 创建
await db.createBook(name: 'Book Name', author: 'Author');

// 查询
await db.getBook(id);
await db.getAllBooks();
await db.searchBooks('keyword');

// 更新
await db.updateBook(book);

// 删除
await db.deleteBook(id);
```

### 章节管理

```dart
// 创建章节（自动更新字数统计和搜索索引）
await db.createChapter(
  bookId: bookId,
  title: 'Chapter Title',
  content: 'Content...',
  sortOrder: 1,
);

// 查询
await db.getChapter(id);
await db.getChaptersByBook(bookId);
await db.getChaptersByVolume(volumeId);

// 全文搜索
await db.searchChapters('keyword', bookId: bookId, limit: 10);

// 更新（自动更新字数和索引）
await db.updateChapter(chapter);

// 删除（自动更新书籍统计）
await db.deleteChapter(id);
```

### 人物管理

```dart
// 创建人物
await db.createCharacter(
  bookId: bookId,
  name: 'Character Name',
  gender: 'Male',
  importance: 'main',
);

// 查询
await db.getCharactersByBook(bookId);
await db.getCharactersByBook(bookId, importance: 'main');

// 更新
await db.updateCharacter(character);

// 删除
await db.deleteCharacter(id);
```

### 灵感管理

```dart
// 创建灵感
await db.createInspiration(
  content: 'Inspiration content...',
  tags: ['tag1', 'tag2'],
  bookId: bookId, // 可选
);

// 查询
await db.getInspirations();
await db.getInspirations(bookId: bookId);

// 更新
await db.updateInspiration(inspiration);

// 删除
await db.deleteInspiration(id);
```

### 创作记录

```dart
// 添加或更新创作记录
await db.addOrUpdateWritingRecord(
  date: '2024-01-01',
  bookId: bookId,
  wordCount: 1000,
  duration: 3600,
);

// 查询记录
await db.getWritingRecords(
  bookId: bookId,
  startDate: '2024-01-01',
  endDate: '2024-01-31',
);

// 获取连续创作天数
final days = await db.getContinuousWritingDays(bookId: bookId);
```

### 统计数据

```dart
// 获取书籍统计信息
final stats = await db.getBookStatistics(bookId);
// 返回：
// {
//   'chapter_count': 10,
//   'total_words': 50000,
//   'volume_count': 2,
//   'character_count': 15,
//   'scene_count': 8,
//   'inspiration_count': 20,
// }
```

## 数据库表结构

详见 `data.dart` 文件中的 `WriteflowDatabaseSchema` 类。

主要表：

- `books` - 书籍表
- `volumes` - 卷表
- `chapters` - 章节表
- `chapter_snapshots` - 章节快照表
- `writing_records` - 创作记录表
- `characters` - 人物表
- `character_relations` - 人物关系表
- `character_appearances` - 人物登场记录表
- `inspirations` - 灵感表
- `settings` - 设定表
- `names` - 名字库表
- `chapter_search` - 全文搜索表（FTS5）

## 实体类

所有实体类定义在 `db_writeflow_entity.dart` 中，包括：

- `Book` - 书籍实体
- `Volume` - 卷实体
- `Chapter` - 章节实体
- `Character` - 人物实体
- `Inspiration` - 灵感实体
- `WritingRecord` - 创作记录实体
- 等等...

每个实体都包含：

- `toMap()` - 转换为 Map
- `fromMap()` - 从 Map 创建
- `copyWith()` - 复制并修改部分字段（部分实体）

## 异常处理

所有数据库操作都进行了异常捕获：

- 创建/查询操作：失败返回 `null`
- 列表查询操作：失败返回 `[]`
- 更新/删除操作：失败返回 `false`
- 统计操作：失败返回 `{}`

示例：

```dart
final book = await db.createBook(name: 'Test');
if (book != null) {
  // 创建成功
  print('Book created: ${book.id}');
} else {
  // 创建失败
  print('Failed to create book');
}
```

## 最佳实践

1. **在 main.dart 中初始化**

   ```dart
   await Get.putAsync(() async => WriteflowDatabase());
   ```

2. **使用 GetX 获取实例**

   ```dart
   final db = Get.find<WriteflowDatabase>();
   ```

3. **检查返回值**

   ```dart
   final book = await db.createBook(name: 'Test');
   if (book != null) {
     // 处理成功情况
   }
   ```

4. **利用自动统计**

   - 创建/更新/删除章节会自动更新书籍统计
   - 创建/更新章节会自动更新搜索索引

5. **使用事务（如需）**
   ```dart
   final db = Get.find<WriteflowDatabase>();
   final database = await db.database;
   await database.transaction((txn) async {
     // 批量操作
   });
   ```

## 与 refs 参考项目的对比

本模块参考了 `refs/data.dart` 的简洁架构：

**相同点：**

- 使用 `GetxService`
- 单类包含所有操作
- 统一的异常处理
- 常量定义表名

**改进点：**

- 更完整的实体模型
- 支持外键约束
- 全文搜索能力
- 自动统计更新
- 更丰富的查询方法

## 注意事项

1. 数据库操作是异步的，必须使用 `await`
2. 删除操作会触发外键级联删除
3. 章节操作会自动更新相关统计和索引
4. 所有 ID 使用 UUID v4
5. 时间字段使用 ISO8601 字符串格式

## 版本历史

- v1.0 - 初始版本，统一架构
