import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/components/text_field.dart';
import 'writeflow_editor_logic.dart';

class WriteflowEditorView extends GetView<WriteflowEditorLogic> {
  const WriteflowEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C1810),
        elevation: 0,
        actions: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
            child: Row(
              children: [
                _buildIconGroup([
                  _buildAppBarIcon(
                    Icons.person_outline,
                    'Name Generator',
                    () => Get.toNamed('/writeflow_name_generator'),
                    isHighlight: true,
                  ),
                  _buildAppBarIcon(
                    Icons.format_list_bulleted,
                    'Outline',
                    () => Get.toNamed(
                      '/writeflow_outline',
                      arguments: {'bookId': controller.bookId},
                    ),
                    isHighlight: true,
                  ),
                  _buildAppBarIcon(
                    Icons.lightbulb_outline,
                    'Inspiration',
                    () => Get.toNamed(
                      '/writeflow_inspiration',
                      arguments: {'bookId': controller.bookId},
                    ),
                    isHighlight: true,
                  ),
                  _buildAppBarIcon(
                    Icons.menu_book_rounded,
                    'Reading Mode',
                    () => Get.toNamed(
                      '/writeflow_reader',
                      arguments: {'bookId': controller.bookId},
                    ),
                    isHighlight: true,
                  ),
                ]),

                _buildDivider(),

                Obx(
                  () => _buildIconGroup([
                    _buildAppBarIcon(
                      Icons.undo,
                      'Undo',
                      controller.canUndo.value ? controller.undo : null,
                      isEnabled: controller.canUndo.value,
                    ),
                    _buildAppBarIcon(
                      Icons.redo,
                      'Redo',
                      controller.canRedo.value ? controller.redo : null,
                      isEnabled: controller.canRedo.value,
                    ),

                    _buildAppBarIcon(
                      Icons.history,
                      'History',
                      controller.showHistory,
                      isHighlight: true,
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.png'),
            fit: BoxFit.contain,
            opacity: 0.4,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(child: _buildEditor()),
              _buildWordCountBadge(),
              _buildToolbar(),
            ],
          ),
        ),
      ),
      floatingActionButton: Stack(
        children: [
          Obx(
            () => Positioned(
              bottom: 80.h,
              right: 12.w,
              child: AnimatedOpacity(
                opacity: controller.showSavedIndicator.value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF4CAF50).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: const Color(0xFF4CAF50),
                        size: 16.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Saved',
                        style: TextStyle(
                          color: const Color(0xFF4CAF50),
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconGroup(List<Widget> icons) {
    return Row(
      children: icons.map((icon) {
        final index = icons.indexOf(icon);
        return Row(
          children: [
            icon,
            if (index < icons.length - 1) SizedBox(width: 4.w),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildAppBarIcon(
    IconData icon,
    String tooltip,
    VoidCallback? onTap, {
    bool isHighlight = false,
    bool isEnabled = true,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(16.r),
          splashColor: (isHighlight ? const Color(0xFFD4A574) : Colors.white)
              .withOpacity(0.2),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6.r)),
            child: Icon(
              icon,
              color: !isEnabled
                  ? Colors.grey.shade600
                  : isHighlight
                  ? const Color(0xFFD4A574)
                  : Colors.grey.shade200,
              size: 22.sp,
              weight: 600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 2,
      height: 20.h,
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(color: Color(0xFFD4A574).withOpacity(0.8)),
    );
  }

  Widget _buildWordCountBadge() {
    return Obx(
      () => Container(
        padding: EdgeInsets.only(right: 12.w, bottom: 8.h),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${controller.wordCount} / ${controller.wordGoal} words (${(controller.progress * 100).toInt()}%)',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade300,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return Obx(
      () => Container(
        padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 12.h),
        child: Column(
          children: [
            Row(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Color(0xFFD4A574),
                      Color(0xFFEFCFA3),
                      Color(0xFFD4A574),
                    ],
                  ).createShader(bounds),
                  child: Text(
                    'CHAPTER ${controller.chapterIndex + 1}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      shadows: [
                        Shadow(
                          color: const Color(0xFFD4A574).withOpacity(0.5),
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: MyTextField(
                    controller: controller.titleController,
                    value: controller.chapter.value?.title ?? '',
                    onChange: (value) {},
                    textStyle: TextStyle(
                      fontSize: 18.sp,
                      color: const Color(0xFFD4A574),
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 0.h,
                    ),
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  size: 16.sp,
                  color: const Color(0xFFD4A574),
                  shadows: [
                    Shadow(
                      color: const Color(0xFFD4A574).withOpacity(0.5),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: MyTextField(
                controller: controller.contentController,
                onChange: (value) {}, // 使用 controller 时 onChange 可以为空
                value: controller.contentController.text,
                hintText: 'Write your story here...',
                textStyle: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  height: 1.6,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w500,
                ),
                keyboardType: TextInputType.multiline,
                maxLines: null,
                minLines: 1,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2C1810).withOpacity(0.95),
            const Color(0xFF2C1810),
          ],
        ),
        border: Border(
          top: BorderSide(
            color: const Color(0xFFD4A574).withOpacity(0.2),
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _buildTextButton('Format', controller.formatText),
            _buildTextButton('Snapshot', controller.createManualSnapshot),
            _buildToolbarButton(',', ''),
            _buildToolbarButton('.', ''),
            _buildToolbarButton(';', ''),
            _buildToolbarButton(':', ''),
            _buildToolbarButton('!', ''),
            _buildToolbarButton('?', ''),
            _buildToolbarButton("''", ''),
            _buildToolbarButton('""', ''),
            _buildToolbarButton('[]', ''),
            _buildToolbarButton('{}', ''),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbarButton(String text, String insertText) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final currentText = controller.contentController.text;
            final selection = controller.contentController.selection;

            final start = selection.start >= 0
                ? selection.start
                : currentText.length;
            final end = selection.end >= 0 ? selection.end : currentText.length;

            final pairedSymbols = {"''": 1, '""': 1, '[]': 1, '{}': 1};

            final newText = currentText.replaceRange(start, end, text);

            final cursorOffset = pairedSymbols.containsKey(text)
                ? start + pairedSymbols[text]!
                : start + text.length;

            controller.contentController.value = TextEditingValue(
              text: newText,
              selection: TextSelection.collapsed(offset: cursorOffset),
            );
          },
          borderRadius: BorderRadius.circular(14.r),
          splashColor: const Color(0xFFD4A574).withOpacity(0.4),
          highlightColor: const Color(0xFFD4A574).withOpacity(0.15),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4A574).withOpacity(0.25),
                  const Color(0xFFD4A574).withOpacity(0.12),
                  const Color(0xFFD4A574).withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: const Color(0xFFD4A574).withOpacity(0.5),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4A574).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15.sp,
                color: const Color(0xFFD4A574),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                shadows: [
                  Shadow(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextButton(String text, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          splashColor: const Color(0xFFD4A574).withOpacity(0.4),
          highlightColor: const Color(0xFFD4A574).withOpacity(0.2),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4A574).withOpacity(0.35),
                  const Color(0xFFD4A574).withOpacity(0.20),
                  const Color(0xFFD4A574).withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: const Color(0xFFD4A574).withOpacity(0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4A574).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFFFFD89B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
