import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';

class WriteflowStatisticsLogic extends GetxController {
  final String? bookId = Get.arguments as String?;

  final selectedTab = 0.obs;
  final tabs = ['Word Count', 'Characters', 'Heatmap', 'Network'];

  final book = Rxn<Book>();
  final isLoading = true.obs;

  final totalWords = 0.obs;
  final totalOutlineWords = 0.obs;
  final chapterCount = 0.obs;
  final inspirationCount = 0.obs;
  final inspirationWords = 0.obs;
  final settingCount = 0.obs;
  final settingWords = 0.obs;

  final chapters = <Chapter>[].obs;

  final avgWordsPerChapter = 0.obs;
  final avgWordsPerDay = 0.obs;
  final characterCount = 0.obs;
  final sceneCount = 0.obs;

  final wordGoal = 50000.obs;
  final progress = 0.0.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    try {
      isLoading.value = true;

      if (bookId == null) {
        errorToast('No book selected');
        return;
      }

      final bookData = await db.getBook(bookId!);
      if (bookData == null) {
        errorToast('Book not found');
        return;
      }
      book.value = bookData;

      final chapterList = await db.getChaptersByBook(bookId!);
      chapters.value = chapterList;
      chapterCount.value = chapterList.length;

      int mainWords = 0;
      int outlineWords = 0;
      for (final chapter in chapterList) {
        mainWords += chapter.wordCount;
        outlineWords += chapter.outlineCount;
      }
      totalWords.value = mainWords;
      totalOutlineWords.value = outlineWords;

      final inspirations = await db.getInspirations(bookId: bookId);
      inspirationCount.value = inspirations.length;
      inspirationWords.value = inspirations.fold<int>(
        0,
        (sum, item) => sum + _countWords(item.content),
      );

      final settings = await db.getSettingsByBook(bookId!);
      settingCount.value = settings.length;
      settingWords.value = settings.fold<int>(
        0,
        (sum, item) => sum + _countWords(item.content ?? ''),
      );

      if (chapterCount.value > 0) {
        avgWordsPerChapter.value = (totalWords.value / chapterCount.value)
            .round();
      }

      final startDate = bookData.createTime;
      final daysSinceStart = DateTime.now().difference(startDate).inDays + 1;
      if (daysSinceStart > 0) {
        avgWordsPerDay.value = (totalWords.value / daysSinceStart).round();
      }

      final categories = await db.getAllSettingCategories();
      final characterCategory = categories.firstWhereOrNull(
        (cat) => cat.name.toLowerCase().contains('character'),
      );
      if (characterCategory != null) {
        final characters = await db.getSettingsByCategory(
          bookId!,
          characterCategory.id,
        );
        characterCount.value = characters.length;
      }

      final sceneCategory = categories.firstWhereOrNull(
        (cat) => cat.name.toLowerCase().contains('scene'),
      );
      if (sceneCategory != null) {
        final scenes = await db.getSettingsByCategory(
          bookId!,
          sceneCategory.id,
        );
        sceneCount.value = scenes.length;
      }

      progress.value = totalWords.value / wordGoal.value;
    } catch (e) {
      errorToast('Failed to load statistics: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onTabChange(int index) {
    selectedTab.value = index;
  }

  void onExport() {
    successToast('Export feature coming soon');
  }

  void onBack() {
    Get.back();
  }

  int _countWords(String text) {
    if (text.isEmpty) return 0;
    return text.replaceAll(RegExp(r'\s'), '').length;
  }
}
