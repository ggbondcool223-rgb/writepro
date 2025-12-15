import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'writeflow_reader_logic.dart';

class WriteflowReaderView extends GetView<WriteflowReaderLogic> {
  const WriteflowReaderView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                SizedBox(height: 40.h),
                _buildHeader(),
                Expanded(child: _buildContent()),
                _buildControls(),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: controller.onBackTap,
            child: Icon(
              Icons.arrow_back,
              color: Colors.grey.shade600,
              size: 24.sp,
            ),
          ),
          Expanded(
            child: Obx(
              () => Text(
                controller.book.value?.name ?? 'Reading',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SizedBox(width: 24.w),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Obx(() {
      if (controller.chapters.isEmpty) {
        return Center(
          child: Text(
            'No chapters available',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade600),
          ),
        );
      }

      return SingleChildScrollView(
        controller: controller.scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < controller.chapters.length; i++)
              _buildChapterSection(controller.chapters[i], i + 1),
          ],
        ),
      );
    });
  }

  Widget _buildChapterSection(chapter, int displayOrder) {
    return Container(
      key: controller.chapterKeys[chapter.id],
      margin: EdgeInsets.only(bottom: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            color: Colors.grey.shade300,
            child: Row(
              children: [
                Text(
                  'Chapter $displayOrder',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                    fontFamily: 'Georgia',
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  chapter.title,
                  style: TextStyle(
                    fontSize: 22.sp,
                    color: Colors.grey.shade900,
                    fontFamily: 'Georgia',
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          if (chapter.content.isNotEmpty)
            ..._buildContentParagraphs(chapter.content)
          else
            Text(
              'No content yet',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey.shade400,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildContentParagraphs(String content) {
    final paragraphs = content.split('\n').where((p) => p.trim().isNotEmpty);
    return paragraphs.map((paragraph) => _buildParagraph(paragraph)).toList();
  }

  Widget _buildParagraph(String text) {
    return Obx(
      () => Padding(
        padding: EdgeInsets.only(left: 6.w, right: 6.w, bottom: 4.h),
        child: Text(
          text,
          style: TextStyle(
            fontSize: controller.fontSize.value.sp,
            height: 1.4,
            color: const Color(0xFF333333),
            fontFamily: 'Georgia',
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 66.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildControlButton(
            Icons.format_size,
            'A-',
            controller.decreaseFontSize,
          ),
          SizedBox(width: 24.w),
          _buildControlButton(
            Icons.format_size,
            'A+',
            controller.increaseFontSize,
            isLarge: true,
          ),
          SizedBox(width: 24.w),
          _buildControlButton(
            Icons.list_alt,
            'Chapters',
            controller.showTableOfContents,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isLarge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isLarge ? 24.sp : 18.sp,
            color: Colors.grey.shade600,
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
