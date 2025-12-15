import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/text_field.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';

class WriteflowInspirationLogic extends GetxController {
  final String bookId = Get.arguments?['bookId'] ?? '';
  final inspirations = <Inspiration>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    if (bookId.isNotEmpty) {
      loadInspirations();
    }
  }

  Future<void> loadInspirations() async {
    try {
      isLoading.value = true;
      final loadedInspirations = await db.getInspirations(bookId: bookId);
      inspirations.value = loadedInspirations;
    } catch (e) {
      errorToast('Failed to load inspirations: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, List<Inspiration>> get groupedInspirations {
    final grouped = <String, List<Inspiration>>{};

    for (final inspiration in filteredInspirations) {
      final dateKey = getDateString(inspiration.createTime);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(inspiration);
    }

    return grouped;
  }

  List<Inspiration> get filteredInspirations {
    if (searchQuery.value.isEmpty) {
      return inspirations;
    }

    return inspirations.where((inspiration) {
      return inspiration.content.toLowerCase().contains(
        searchQuery.value.toLowerCase(),
      );
    }).toList();
  }

  Future<void> search(String query) async {
    searchQuery.value = query;

    if (query.trim().isEmpty) {
      return;
    }

    try {
      await loadInspirations();
    } catch (e) {
      errorToast('Failed to search: $e');
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    loadInspirations();
  }

  void onAddInspirationTap() {
    final contentController = TextEditingController();
    final tagsController = TextEditingController();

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
                'New Inspiration',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Content',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: '',
                onChange: (value) => contentController.text = value,
                hintText: 'Write your inspiration here...',
                prefixIcon: Icons.lightbulb_outline,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: const Color(0xFFD4A574),
                minLines: 2,
                maxLines: 5,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              ),
              SizedBox(height: 16.h),
              Text(
                'Tags (Optional)',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: '',
                onChange: (value) => tagsController.text = value,
                hintText: 'e.g., plot, character, scene',
                prefixIcon: Icons.label_outline,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: const Color(0xFFD4A574),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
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
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: () => _createInspiration(
                      contentController.text,
                      tagsController.text,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4A574),
                      foregroundColor: const Color(0xFF2C1810),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createInspiration(String content, String tagsStr) async {
    if (content.trim().isEmpty) {
      errorToast('Please enter inspiration content');
      return;
    }

    try {
      Get.back();
      isLoading.value = true;

      final tags = tagsStr
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      await db.createInspiration(
        bookId: bookId,
        content: content.trim(),
        tags: tags.isEmpty ? null : tags,
      );

      await loadInspirations();
      successToast('Inspiration saved');
    } catch (e) {
      errorToast('Failed to save inspiration: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<String> _parseTags(String tagsJson) {
    try {
      return tagsJson
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
    } catch (e) {
      return [];
    }
  }

  void editInspiration(Inspiration inspiration) {
    final contentController = TextEditingController(text: inspiration.content);
    final tagsController = TextEditingController(
      text: inspiration.tags != null
          ? _parseTags(inspiration.tags!).join(', ')
          : '',
    );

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
                'Edit Inspiration',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Content',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: inspiration.content,
                onChange: (value) => contentController.text = value,
                hintText: 'Write your inspiration here...',
                prefixIcon: Icons.lightbulb_outline,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: const Color(0xFFD4A574),
                maxLines: 5,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Tags (Optional)',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: inspiration.tags != null
                    ? _parseTags(inspiration.tags!).join(', ')
                    : '',
                onChange: (value) => tagsController.text = value,
                hintText: 'e.g., plot, character, scene',
                prefixIcon: Icons.label_outline,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: const Color(0xFFD4A574),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: const Color(0xFFD4A574).withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(
                    color: Color(0xFFD4A574),
                    width: 2,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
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
                  SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: () => _updateInspiration(
                      inspiration,
                      contentController.text,
                      tagsController.text,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4A574),
                      foregroundColor: const Color(0xFF2C1810),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateInspiration(
    Inspiration inspiration,
    String content,
    String tagsStr,
  ) async {
    if (content.trim().isEmpty) {
      errorToast('Please enter inspiration content');
      return;
    }

    try {
      Get.back();
      isLoading.value = true;

      final tags = tagsStr
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final updatedInspiration = inspiration.copyWith(
        content: content.trim(),
        tags: tags.isEmpty ? null : tags.join(','),
      );

      await db.updateInspiration(updatedInspiration);
      await loadInspirations();
      successToast('Inspiration updated');
    } catch (e) {
      errorToast('Failed to update inspiration: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void confirmDeleteInspiration(Inspiration inspiration) {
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
                'Delete Inspiration',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Are you sure you want to delete this inspiration?',
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
              SizedBox(height: 20.h),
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
                      Get.back();
                      await _deleteInspiration(inspiration);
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

  Future<void> _deleteInspiration(Inspiration inspiration) async {
    try {
      isLoading.value = true;
      await db.deleteInspiration(inspiration.id);
      await loadInspirations();
      successToast('Inspiration deleted');
    } catch (e) {
      errorToast('Failed to delete inspiration: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
