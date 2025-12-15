import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';
import '../../components/text_field.dart';

class WriteflowChaptersLogic extends GetxController {
  final tabs = ['Characters', 'Chapters', 'Outline', 'Ideas'];

  final String bookId = Get.arguments?['bookId'] ?? '';
  final book = Rxn<Book>();
  final chapters = <Chapter>[].obs;
  final isLoading = false.obs;

  final searchKeyword = ''.obs;
  final searchResults = <SearchResult>[].obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    if (bookId.isNotEmpty) {
      loadData();
    } else {
      errorToast('Book not found');
      Get.back();
    }
  }

  Future<void> loadData() async {
    await Future.wait([loadBook(), loadChapters()]);
  }

  Future<void> loadBook() async {
    try {
      final loadedBook = await db.getBook(bookId);
      if (loadedBook != null) {
        book.value = loadedBook;
      }
    } catch (e) {
      errorToast('Failed to load book: $e');
    }
  }

  Future<void> loadChapters() async {
    try {
      isLoading.value = true;
      final loadedChapters = await db.getChaptersByBook(bookId);
      chapters.value = loadedChapters;
    } catch (e) {
      errorToast('Failed to load chapters: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onTabTap(int index) {
    switch (index) {
      case 0:
        onAddChapterTap();
        break;
      case 1:
        Get.toNamed('/writeflow_name_generator');
        break;
      case 2:
        Get.toNamed(
          '/writeflow_outline',
          arguments: {'bookId': bookId},
        );
        break;
      case 3:
        Get.toNamed(
          '/writeflow_inspiration',
          arguments: {'bookId': bookId},
        );
        break;
      case 4:
        Get.toNamed(
          '/writeflow_reader',
          arguments: {'bookId': bookId, 'chapterId': chapters.first.id},
        );
        break;
    }
  }

  void onBackTap() {
    Get.back();
  }

  Future<void> onChapterTap(String chapterId) async {
    await Get.toNamed(
      '/writeflow_editor',
      arguments: {
        'bookId': bookId,
        'chapterId': chapterId,
        'chapterIndex': chapters.indexOf(
          chapters.firstWhere((chapter) => chapter.id == chapterId),
        ),
      },
    );
    await loadChapters();
  }

  void onAddChapterTap() {
    final titleController = TextEditingController();
    final wordGoalController = TextEditingController(text: '2000');

    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF2C1810),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: const Color(0xFFD4A574).withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create New Chapter',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              const SizedBox(height: 20),
              MyTextField(
                value: '',
                onChange: (value) => titleController.text = value,
                hintText: 'Chapter Title',
                prefixIcon: Icons.title,
                textStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                iconColor: const Color(0xFFD4A574),
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              ),
              const SizedBox(height: 16),
              Text(
                'Word Goal (Optional)',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 8),
              MyTextField(
                value: '2000',
                onChange: (value) => wordGoalController.text = value,
                hintText: 'e.g. 2000',
                prefixIcon: Icons.edit_note,
                keyboardType: TextInputType.number,
                textStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
                iconColor: const Color(0xFFD4A574),
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _createChapter(
                      titleController.text,
                      wordGoalController.text,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4A574),
                      foregroundColor: const Color(0xFF2C1810),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Create'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createChapter(String title, String wordGoalText) async {
    if (title.trim().isEmpty) {
      errorToast('Please enter chapter title');
      return;
    }

    int? wordGoal;
    if (wordGoalText.trim().isNotEmpty) {
      wordGoal = int.tryParse(wordGoalText.trim()) ?? 2000;
    } else {
      wordGoal = 2000;
    }

    try {
      Get.back();
      isLoading.value = true;

      final chapter = await db.createChapter(
        bookId: bookId,
        title: title.trim(),
        sortOrder: chapters.length,
        wordGoal: wordGoal,
      );

      await loadChapters();
      successToast('Chapter created successfully');

      if (chapter != null) {
        onChapterTap(chapter.id);
      }
    } catch (e) {
      errorToast('Failed to create chapter: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onChapterMenuTap(Chapter chapter) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Chapter'),
              onTap: () {
                Get.back();
                onChapterTap(chapter.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete Chapter'),
              onTap: () {
                Get.back();
                confirmDeleteChapter(chapter);
              },
            ),
          ],
        ),
      ),
    );
  }

  void confirmDeleteChapter(Chapter chapter) {
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF2C1810),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: const Color(0xFFD4A574).withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete Chapter',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to delete "${chapter.title}"?',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      try {
                        Get.back();
                        await db.deleteChapter(chapter.id);
                        await loadChapters();
                        successToast('Chapter deleted successfully');
                      } catch (e) {
                        errorToast('Failed to delete chapter: $e');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatUpdateTime(DateTime updateTime) {
    final now = DateTime.now();
    final difference = now.difference(updateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return getDateString(updateTime);
    }
  }

  double getChapterProgress(Chapter chapter) {
    if (chapter.wordGoal == null || chapter.wordGoal == 0) return 0.0;
    return (chapter.wordCount / chapter.wordGoal!).clamp(0.0, 1.0);
  }

  Future<void> onChapterReorder(int oldIndex, int newIndex) async {
    try {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final chapter = chapters.removeAt(oldIndex);
      chapters.insert(newIndex, chapter);

      await db.updateChapterOrders(chapters);
    } catch (e) {
      errorToast('Failed to reorder chapters: $e');
      await loadChapters();
    }
  }

  void onSearchChanged(String keyword) {
    searchKeyword.value = keyword;

    if (keyword.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    final results = <SearchResult>[];
    final lowerKeyword = keyword.toLowerCase();

    for (int i = 0; i < chapters.length; i++) {
      final chapter = chapters[i];
      int matchCount = 0;

      if (chapter.title.toLowerCase().contains(lowerKeyword)) {
        matchCount++;
      }

      if (chapter.content.isNotEmpty) {
        final content = chapter.content.toLowerCase();
        int fromIndex = 0;
        while ((fromIndex = content.indexOf(lowerKeyword, fromIndex)) != -1) {
          matchCount++;
          fromIndex += lowerKeyword.length;
        }
      }

      if (matchCount > 0) {
        results.add(
          SearchResult(
            chapterNumber: i + 1,
            chapterTitle: chapter.title,
            matchCount: matchCount,
            chapterId: chapter.id,
          ),
        );
      }
    }

    searchResults.value = results;
  }

  void onClearSearch() {
    searchKeyword.value = '';
    searchResults.clear();
  }
}

class SearchResult {
  final int chapterNumber;
  final String chapterTitle;
  final int matchCount;
  final String chapterId;

  SearchResult({
    required this.chapterNumber,
    required this.chapterTitle,
    required this.matchCount,
    required this.chapterId,
  });
}
