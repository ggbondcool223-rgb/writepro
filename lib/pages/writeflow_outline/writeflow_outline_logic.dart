import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';
import '../../components/text_field.dart';

class WriteflowOutlineLogic extends GetxController {
  final String bookId = Get.arguments?['bookId'] ?? '';

  final categories = <SettingCategory>[].obs;
  final categorySettings = <String, List<Setting>>{}.obs;
  final isLoading = false.obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      await loadCategories();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategories() async {
    try {
      final loadedCategories = await db.getAllSettingCategories();
      categories.value = loadedCategories;

      for (final category in loadedCategories) {
        final settings = await db.getSettingsByCategory(bookId, category.id);
        categorySettings[category.id] = settings;
      }
    } catch (e) {
      errorToast('Failed to load outlines: $e');
    }
  }

  List<Setting> getSettingsForCategory(String categoryId) {
    return categorySettings[categoryId] ?? [];
  }

  int get totalOutlineCount => categories.length;

  void onBackTap() {
    Get.back();
  }

  void onAddSettingTap(SettingCategory category) {
    final nameController = TextEditingController();
    final contentController = TextEditingController();

    Color categoryColor = const Color(0xFFD4A574);
    if (category.color != null) {
      try {
        categoryColor = Color(int.parse(category.color!));
      } catch (e) {
        categoryColor = const Color(0xFFD4A574);
      }
    }

    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF2C1810),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: categoryColor.withOpacity(0.5), width: 1.5),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Setting - ${category.name}',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: categoryColor,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Name',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: '',
                onChange: (value) => nameController.text = value,
                hintText: 'e.g. Character Name',
                prefixIcon: Icons.person,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: categoryColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: categoryColor.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: categoryColor, width: 2),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Content (Optional)',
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
                hintText: 'Description or details...',
                prefixIcon: Icons.description,
                textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
                iconColor: categoryColor,
                maxLines: 3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: categoryColor.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: categoryColor, width: 2),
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
                    onPressed: () => _createSetting(
                      category.id,
                      nameController.text,
                      contentController.text,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: categoryColor,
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

  Future<void> _createSetting(
    String categoryId,
    String name,
    String content,
  ) async {
    if (name.trim().isEmpty) {
      errorToast('Please enter setting name');
      return;
    }

    try {
      Get.back();
      isLoading.value = true;

      final setting = await db.createSetting(
        bookId: bookId,
        categoryId: categoryId,
        name: name.trim(),
        content: content.trim().isEmpty ? null : content.trim(),
      );

      if (setting != null) {
        await loadCategories();
        successToast('Setting added successfully');
      } else {
        errorToast('Failed to add setting');
      }
    } catch (e) {
      errorToast('Failed to add setting: $e');
    } finally {
      isLoading.value = false;
    }
  }

  final categoryColors = [
    '0xFFD4A574', // Gold
    '0xFF8B7355', // Brown
    '0xFF6B8E23', // Olive Green
    '0xFF4682B4', // Steel Blue
    '0xFF9370DB', // Medium Purple
    '0xFFDC143C', // Crimson
    '0xFFFF8C00', // Dark Orange
    '0xFF20B2AA', // Light Sea Green
  ];

  final selectedColor = '0xFFD4A574'.obs;

  void onAddOutlineTap() {
    final titleController = TextEditingController();
    selectedColor.value = categoryColors[0];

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
                'Add Outline Category',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Category Name',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              MyTextField(
                value: '',
                onChange: (value) => titleController.text = value,
                hintText: 'e.g. Character, Location, Item',
                prefixIcon: Icons.category,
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
              SizedBox(height: 16.h),
              Text(
                'Color',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              Obx(
                () => Wrap(
                  spacing: 12.w,
                  runSpacing: 12.h,
                  children: categoryColors.map((colorStr) {
                    final color = Color(int.parse(colorStr));
                    final isSelected = selectedColor.value == colorStr;
                    return GestureDetector(
                      onTap: () => selectedColor.value = colorStr,
                      child: Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20.sp,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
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
                    onPressed: () => _createOutlineLevel1(
                      titleController.text,
                      selectedColor.value,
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

  Future<void> _createOutlineLevel1(String title, String color) async {
    if (title.trim().isEmpty) {
      errorToast('Please enter category name');
      return;
    }

    try {
      Get.back();
      isLoading.value = true;

      final category = await db.createSettingCategory(
        name: title.trim(),
        color: color,
      );

      if (category != null) {
        await loadCategories();
        successToast('Outline category added successfully');
      } else {
        errorToast('Failed to add outline category');
      }
    } catch (e) {
      errorToast('Failed to add outline category: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmDeleteSetting(Setting setting) async {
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
                'Delete Setting',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Are you sure you want to delete "${setting.name}"?',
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
                      try {
                        Get.back();
                        isLoading.value = true;

                        final success = await db.deleteSetting(setting.id);
                        if (success) {
                          await loadCategories();
                          successToast('Setting deleted successfully');
                        } else {
                          errorToast('Failed to delete setting');
                        }
                      } catch (e) {
                        errorToast('Failed to delete setting: $e');
                      } finally {
                        isLoading.value = false;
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

  Future<void> confirmDeleteOutline(SettingCategory category) async {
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
                'Delete Outline Category',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Are you sure you want to delete category "${category.name}"?',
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
                      try {
                        Get.back();
                        isLoading.value = true;

                        final success = await db.deleteSettingCategory(
                          category.id,
                        );
                        if (success) {
                          await loadCategories();
                          successToast('Outline category deleted successfully');
                        } else {
                          errorToast('Failed to delete outline category');
                        }
                      } catch (e) {
                        errorToast('Failed to delete outline category: $e');
                      } finally {
                        isLoading.value = false;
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
}
