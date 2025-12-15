import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/writeflow_floating_button.dart';
import '../../components/text_field.dart';
import 'writeflow_chapters_logic.dart';

class WriteflowChaptersView extends GetView<WriteflowChaptersLogic> {
  const WriteflowChaptersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        title: Obx(() => Text(controller.book.value?.name ?? 'Loading...')),
        actions: [
          PopupMenuButton<int>(
            icon: Icon(
              Icons.more_horiz,
              color: const Color(0xFFD4A574),
              size: 24.sp,
            ),
            color: const Color(0xFF2C1810),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: BorderSide(
                color: const Color(0xFFD4A574).withOpacity(0.5),
                width: 1.5,
              ),
            ),
            offset: Offset(0, 40.h),
            onSelected: (value) => controller.onTabTap(value),
            itemBuilder: (context) => [
              _buildPopupMenuItem(0, 'New Chapter', Icons.add),
              _buildPopupMenuItem(1, 'Name Generator', Icons.person_outline),
              _buildPopupMenuItem(2, 'Outline', Icons.format_list_bulleted),
              _buildPopupMenuItem(3, 'Inspiration', Icons.lightbulb_outline),
              _buildPopupMenuItem(4, 'Reading Mode', Icons.menu_book_rounded),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.png'),
            fit: BoxFit.contain,
            opacity: 0.8,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              Divider(color: Color(0xFF424242), height: 1.h),
              Expanded(child: _buildChapterList()),
            ],
          ),
        ),
      ),
      floatingActionButton: Stack(
        children: [
          WriteflowFloatingButton(onPressed: controller.onAddChapterTap),
        ],
      ),
    );
  }

  PopupMenuItem<int> _buildPopupMenuItem(
    int value,
    String label,
    IconData icon,
  ) {
    return PopupMenuItem<int>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFD4A574), size: 20.sp),
          SizedBox(width: 12.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Obx(
      () => MyTextField(
        value: controller.searchKeyword.value,
        onChange: controller.onSearchChanged,
        hintText: 'Search chapters and content...',
        prefixIcon: Icons.search,
        suffixIcon: controller.searchKeyword.value.isNotEmpty
            ? Icons.clear
            : null,
        iconColor: Color(0xFFD4A574),
        onSuffixIconPressed: controller.onClearSearch,
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
        border: InputBorder.none,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      ),
    );
  }

  Widget _buildChapterList() {
    return Obx(() {
      if (controller.searchKeyword.value.isNotEmpty) {
        return _buildSearchResults();
      }

      if (controller.isLoading.value && controller.chapters.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.chapters.isEmpty) {
        return Center(
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFF3d2a1f).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.article_outlined,
                  size: 64.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
                SizedBox(height: 16.h),
                Text(
                  'No chapters yet',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white.withOpacity(0.7),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tap + button to create your first chapter',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: 56.h),
              ],
            ),
          ),
        );
      }

      return ReorderableListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        itemCount: controller.chapters.length,
        onReorder: controller.onChapterReorder,
        proxyDecorator: (child, index, animation) {
          return child;
        },
        itemBuilder: (context, index) {
          final chapter = controller.chapters[index];
          return _buildChapterItem(
            chapter,
            index + 1,
            key: ValueKey(chapter.id),
          );
        },
      );
    });
  }

  Widget _buildChapterItem(chapter, int chapterNumber, {required Key key}) {
    final chapterIndex = controller.chapters.indexOf(chapter);

    return Container(
      key: key,
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Color(0xFF2C1810).withOpacity(0.8),
        border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: chapterIndex,
            child: Icon(
              Icons.menu,
              color: const Color(0xFFD4A574).withOpacity(0.6),
              size: 24.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: GestureDetector(
              onTap: () => controller.onChapterTap(chapter.id),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Chapter $chapterNumber',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFD4A574),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          chapter.title,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.text_fields,
                        size: 14.sp,
                        color: Colors.grey.shade400,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${_formatWordCount(chapter.wordCount)} words',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Icon(
                        Icons.access_time,
                        size: 14.sp,
                        color: Colors.grey.shade400,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        controller.formatUpdateTime(chapter.updateTime),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => controller.confirmDeleteChapter(chapter),
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red.shade300,
                size: 20.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatWordCount(int count) {
    return count.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Widget _buildSearchResults() {
    return Obx(() {
      if (controller.searchResults.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 64.sp,
                color: Colors.white.withOpacity(0.5),
              ),
              SizedBox(height: 16.h),
              Text(
                'No results found',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Try different keywords',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        itemCount: controller.searchResults.length,
        itemBuilder: (context, index) {
          final result = controller.searchResults[index];
          return _buildSearchResultItem(result);
        },
      );
    });
  }

  Widget _buildSearchResultItem(SearchResult result) {
    return GestureDetector(
      onTap: () => controller.onChapterTap(result.chapterId),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Color(0xFF2C1810).withOpacity(0.8),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4A574).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Chapter ${result.chapterNumber}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFD4A574),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    result.chapterTitle,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(Icons.search, size: 14.sp, color: Colors.grey.shade400),
                SizedBox(width: 6.w),
                Text(
                  '${result.matchCount} ${result.matchCount == 1 ? 'match' : 'matches'} found',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
