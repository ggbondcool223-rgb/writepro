import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';

class WriteflowReaderLogic extends GetxController {
  final fontSize = 18.0.obs;
  final scrollController = ScrollController();
  final Map<String, GlobalKey> chapterKeys = {};

  final book = Rxn<Book>();
  final chapters = <Chapter>[].obs;
  final isLoading = true.obs;

  late final String bookId;
  String? targetChapterId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    bookId = args?['bookId'] ?? '';
    targetChapterId = args?['chapterId'];

    _loadData();
  }

  Future<void> _loadData() async {
    try {
      isLoading.value = true;
      final db = Get.find<WriteflowDatabase>();

      final bookData = await db.getBook(bookId);
      if (bookData != null) {
        book.value = bookData;
      }

      final chaptersList = await db.getChaptersByBook(bookId);
      chapters.value = chaptersList;

      if (chaptersList.isNotEmpty) {
        if (chaptersList.length > 1) {}
      }

      for (var chapter in chaptersList) {
        chapterKeys[chapter.id] = GlobalKey();
      }

      isLoading.value = false;

      if (targetChapterId != null && targetChapterId!.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _scrollToChapter(targetChapterId!);
        });
      }
    } catch (e) {
      isLoading.value = false;
    }
  }

  void _scrollToChapter(String chapterId) {
    final key = chapterKeys[chapterId];
    if (key != null) {
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (key.currentContext != null) {
            Scrollable.ensureVisible(
              key.currentContext!,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    }
  }

  void showTableOfContents() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: _buildTableOfContentsDialog(),
      ),
    );
  }

  Widget _buildTableOfContentsDialog() {
    return Container(
      constraints: BoxConstraints(
        maxHeight: Get.height * 0.7,
        maxWidth: Get.width * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Table of Contents',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Flexible(
            child: Obx(
              () => ListView.builder(
                shrinkWrap: true,
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = chapters[index];
                  return _buildChapterItem(chapter, index + 1);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterItem(Chapter chapter, int displayOrder) {
    return InkWell(
      onTap: () {
        Get.back();
        _scrollToChapter(chapter.id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4EFF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                '$displayOrder',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6B4EFF),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${chapter.wordCount} words',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void onBackTap() {
    Get.back();
  }

  void increaseFontSize() {
    if (fontSize.value < 24) {
      fontSize.value += 2;
    }
  }

  void decreaseFontSize() {
    if (fontSize.value > 14) {
      fontSize.value -= 2;
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
