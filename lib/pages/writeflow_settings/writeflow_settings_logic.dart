import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';

class WriteflowSettingsLogic extends GetxController {
  final String appVersion = '1.0.0';
  final totalBooks = 0.obs;
  final totalChapters = 0.obs;
  final totalWords = 0.obs;
  final isLoading = false.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    try {
      isLoading.value = true;

      final books = await db.getAllBooks();
      totalBooks.value = books.length;

      int chaptersCount = 0;
      int wordsCount = 0;

      for (final book in books) {
        chaptersCount += (book.chapterCount as num).toInt();
        wordsCount += (book.wordCount as num).toInt();
      }

      totalChapters.value = chaptersCount;
      totalWords.value = wordsCount;
    } catch (e) {
      errorToast('Failed to load statistics: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onStatisticsTap() async {
    try {
      final books = await db.getAllBooks();

      if (books.isEmpty) {
        errorToast('No books found. Create a book first.');
        return;
      }

      if (books.length == 1) {
        Get.toNamed('/writeflow_statistics', arguments: books.first.id);
        return;
      }

      _showBookSelectionDialog(books);
    } catch (e) {
      errorToast('Failed to load books: $e');
    }
  }

  void onToolsTap() {
    successToast('Tools page coming soon');
  }

  Future<void> onExportTap() async {
    try {
      final books = await db.getAllBooks();

      if (books.isEmpty) {
        errorToast('No books found. Create a book first.');
        return;
      }

      _showExportBookSelectionDialog(books);
    } catch (e) {
      errorToast('Failed to load books: $e');
    }
  }

  Future<void> _exportBook(Book book) async {
    try {
      isLoading.value = true;

      final chapters = await db.getChaptersByBook(book.id);

      if (chapters.isEmpty) {
        errorToast('No chapters to export');
        isLoading.value = false;
        return;
      }

      final buffer = StringBuffer();

      for (int i = 0; i < chapters.length; i++) {
        final chapter = chapters[i];
        final chapterNumber = i + 1;

        final chapterTitle = 'Chapter $chapterNumber ${chapter.title}';
        final lineLength = 60;
        final padding = (lineLength - chapterTitle.length) ~/ 2;
        final centeredTitle = ' ' * (padding > 0 ? padding : 0) + chapterTitle;

        buffer.writeln();
        buffer.writeln(centeredTitle);
        buffer.writeln();

        if (chapter.content.isNotEmpty) {
          final paragraphs = chapter.content
              .split('\n')
              .where((p) => p.trim().isNotEmpty)
              .toList();

          for (final paragraph in paragraphs) {
            buffer.writeln(paragraph.trim());
            buffer.writeln();
          }
        }

        if (i < chapters.length - 1) {
          buffer.writeln();
        }
      }

      final directory = await getTemporaryDirectory();
      final fileName = '${book.name}.txt';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(buffer.toString());

      final result = await Share.shareXFiles([
        XFile(filePath),
      ], subject: book.name);

      if (result.status == ShareResultStatus.success) {
        successToast('Book exported successfully');
      }
    } catch (e) {
      errorToast('Failed to export book: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onDeleteAllDataTap() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete All Data'),
        content: const Text(
          'Are you sure you want to delete all data? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back(); // 关闭对话框
              await _performDeleteAllData();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteAllData() async {
    try {
      isLoading.value = true;

      final success = await db.deleteAllData();

      if (success) {
        await loadStatistics();
        successToast('All data deleted successfully');
      } else {
        errorToast('Failed to delete data');
      }
    } catch (e) {
      errorToast('Delete failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _showExportBookSelectionDialog(List<Book> books) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: Get.height * 0.7,
            maxWidth: Get.width * 0.85,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFD4A574).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                        ).createShader(bounds),
                        child: const Text(
                          'Select Book to Export',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Color(0xFFD4A574),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return GestureDetector(
                      onTap: () {
                        Get.back();
                        _exportBook(book);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD4A574).withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFB84D),
                                    Color(0xFFE8956C),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.article,
                                        size: 14,
                                        color: Colors.grey.shade400,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '${book.chapterCount} chapters',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFFD4A574),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookSelectionDialog(List<Book> books) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: Get.height * 0.7,
            maxWidth: Get.width * 0.85,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFD4A574).withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                        ).createShader(bounds),
                        child: const Text(
                          'Select a Book',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Color(0xFFD4A574),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.toNamed(
                          '/writeflow_statistics',
                          arguments: book.id,
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD4A574).withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFB84D),
                                    Color(0xFFE8956C),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.article,
                                        size: 14,
                                        color: Colors.grey.shade400,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '${book.chapterCount} chapters',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFFD4A574),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
