import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';
import '../../components/text_field.dart';

class WriteflowBookshelfLogic extends GetxController {
  final books = <Book>[].obs;
  final isLoading = false.obs;
  final bookOrder = <String>[].obs; // 书籍ID排序列表
  final isGridMode = true.obs; // 是否为书架模式（网格），默认为书架模式

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    _loadViewMode();
    loadBooks();
  }

  Future<void> _loadViewMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getBool('bookshelf_grid_mode');
      if (savedMode != null) {
        isGridMode.value = savedMode;
      }
    } catch (e) {}
  }

  Future<void> _saveViewMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('bookshelf_grid_mode', isGridMode.value);
    } catch (e) {}
  }

  Future<void> loadBooks() async {
    try {
      isLoading.value = true;
      final loadedBooks = await db.getAllBooks();
      await _loadBookOrder();
      _sortBooksByCustomOrder(loadedBooks);
      books.value = loadedBooks;
    } catch (e) {
      errorToast('Failed to load books: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadBookOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final orderJson = prefs.getString('book_order');
      if (orderJson != null) {
        final orderList = jsonDecode(orderJson) as List;
        bookOrder.value = orderList.cast<String>();
      }
    } catch (e) {
      bookOrder.value = [];
    }
  }

  Future<void> _saveBookOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final orderJson = jsonEncode(bookOrder);
      await prefs.setString('book_order', orderJson);
    } catch (e) {
      errorToast('Failed to save book order: $e');
    }
  }

  void _sortBooksByCustomOrder(List<Book> bookList) {
    if (bookOrder.isEmpty) {
      bookList.sort((a, b) => b.updateTime.compareTo(a.updateTime));
      bookOrder.value = bookList.map((book) => book.id).toList();
    } else {
      bookList.sort((a, b) {
        final indexA = bookOrder.indexOf(a.id);
        final indexB = bookOrder.indexOf(b.id);

        if (indexA == -1 && indexB == -1) return 0;
        if (indexA == -1) return 1;
        if (indexB == -1) return -1;

        return indexA.compareTo(indexB);
      });

      final currentIds = bookList.map((book) => book.id).toList();
      final newIds = currentIds.where((id) => !bookOrder.contains(id)).toList();
      if (newIds.isNotEmpty) {
        bookOrder.addAll(newIds);
      }
    }
  }

  Future<void> reorderBooks(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final book = books.removeAt(oldIndex);
    books.insert(newIndex, book);

    bookOrder.value = books.map((book) => book.id).toList();
    await _saveBookOrder();

    books.refresh();
  }

  void onNewBookTap() {
    final nameController = TextEditingController();
    final authorController = TextEditingController();
    final selectedCover = 'assets/cover/3.webp'.obs;
    final customCoverPath = Rxn<String>();

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C1810),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                  ).createShader(bounds),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_stories,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Create New Book',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                MyTextField(
                  value: '',
                  onChange: (value) => nameController.text = value,
                  hintText: 'Book Name',
                  prefixIcon: Icons.book,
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                ),
                SizedBox(height: 16.h),
                MyTextField(
                  value: '',
                  onChange: (value) => authorController.text = value,
                  hintText: 'Author Name (Optional)',
                  prefixIcon: Icons.person,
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                ),
                SizedBox(height: 16.h),
                Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Book Cover',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD4A574),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Container(
                            width: 80.w,
                            height: 100.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: const Color(0xFFD4A574).withOpacity(0.5),
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: customCoverPath.value != null
                                  ? Image.file(
                                      File(customCoverPath.value!),
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      selectedCover.value,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: () => _showCoverPicker(
                                    selectedCover,
                                    customCoverPath,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFD4A574,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: const Color(
                                          0xFFD4A574,
                                        ).withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.collections,
                                          color: const Color(0xFFD4A574),
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          'Choose Cover',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                InkWell(
                                  onTap: () => _pickCustomCover(
                                    customCoverPath,
                                    selectedCover,
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFD4A574,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: const Color(
                                          0xFFD4A574,
                                        ).withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.upload_file,
                                          color: const Color(0xFFD4A574),
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          'Upload Custom',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      height: 40.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: ElevatedButton(
                        onPressed: () => _createBook(
                          nameController.text,
                          authorController.text,
                          customCoverPath.value ?? selectedCover.value,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          minimumSize: Size.zero,
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                        ),
                        child: Text(
                          'Create',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createBook(String name, String author, String cover) async {
    if (name.trim().isEmpty) {
      errorToast('Please enter book name');
      return;
    }

    try {
      Get.back(); // Close dialog first
      isLoading.value = true;

      final book = await db.createBook(
        name: name.trim(),
        author: author.trim().isEmpty ? null : author.trim(),
        cover: cover,
      );

      if (book != null) {
        bookOrder.insert(0, book.id);
        await _saveBookOrder();

        await loadBooks();
        successToast('Book created successfully');
      } else {
        errorToast('Failed to create book');
      }
    } catch (e) {
      errorToast('Failed to create book: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onBookTap(String bookId) async {
    await Get.toNamed(
      '/writeflow_chapters',
      arguments: {'bookId': bookId},
    );
    await loadBooks();
  }

  void onCalendarTap() {
    Get.toNamed('/writeflow_calendar');
  }

  void toggleViewMode() {
    isGridMode.value = !isGridMode.value;
    _saveViewMode();
  }

  void showSortOptions() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          height: 600.h,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C1810),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                    ).createShader(bounds),
                    child: Row(
                      children: [
                        Icon(Icons.reorder, color: Colors.white, size: 24.sp),
                        SizedBox(width: 12.w),
                        Text(
                          'Sort Books',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(
                      Icons.close,
                      color: Colors.white.withOpacity(0.7),
                      size: 24.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                'Drag to reorder books',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: Obx(
                  () => books.isEmpty
                      ? Center(
                          child: Text(
                            'No books to sort',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          itemCount: books.length,
                          onReorder: reorderBooks,
                          buildDefaultDragHandles: false,
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return ReorderableDragStartListener(
                              key: ValueKey(book.id),
                              index: index,
                              child: _buildDraggableBookItem(book, index),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableBookItem(Book book, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFF3d2a1f).withOpacity(0.8),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.drag_indicator,
            color: const Color(0xFFD4A574),
            size: 24.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              book.name,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${index + 1}',
            style: TextStyle(
              fontSize: 14.sp,
              color: const Color(0xFFD4A574),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void onBookMenuTap(Book book) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: const Color(0xFF2C1810),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          border: Border(
            top: BorderSide(
              color: const Color(0xFFD4A574).withOpacity(0.5),
              width: 1.5,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: const Color(0xFFD4A574).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            _buildMenuOption(
              icon: Icons.edit,
              title: 'Edit Book',
              onTap: () {
                Get.back();
                _editBook(book);
              },
            ),
            SizedBox(height: 8.h),
            _buildMenuOption(
              icon: Icons.delete_outline,
              title: 'Delete Book',
              color: Colors.red.shade400,
              onTap: () {
                Get.back();
                _confirmDeleteBook(book);
              },
            ),
            SizedBox(height: 8.h),
            _buildMenuOption(
              icon: Icons.file_download_outlined,
              title: 'Export Book',
              onTap: () {
                Get.back();
                _exportBook(book);
              },
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final itemColor = color ?? const Color(0xFFD4A574);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: itemColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: itemColor, size: 24.sp),
            SizedBox(width: 16.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: Colors.white.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  void _editBook(Book book) {
    final nameController = TextEditingController(text: book.name);
    final authorController = TextEditingController(text: book.author ?? '');
    final selectedCover = (book.cover ?? 'assets/cover/2.webp').obs;
    final customCoverPath = Rxn<String>();

    if (book.cover != null && !book.cover!.startsWith('assets/')) {
      customCoverPath.value = book.cover;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C1810),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                ).createShader(bounds),
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Colors.white, size: 24.sp),
                    SizedBox(width: 12.w),
                    Text(
                      'Edit Book',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              MyTextField(
                value: book.name,
                onChange: (value) => nameController.text = value,
                hintText: 'Book Name',
                prefixIcon: Icons.book,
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
              SizedBox(height: 16.h),
              MyTextField(
                value: book.author ?? '',
                onChange: (value) => authorController.text = value,
                hintText: 'Author Name (Optional)',
                prefixIcon: Icons.person,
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
              SizedBox(height: 16.h),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Cover',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFD4A574),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Container(
                          width: 80.w,
                          height: 100.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: const Color(0xFFD4A574).withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: customCoverPath.value != null
                                ? Image.file(
                                    File(customCoverPath.value!),
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    selectedCover.value,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () => _showCoverPicker(
                                  selectedCover,
                                  customCoverPath,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFD4A574,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFD4A574,
                                      ).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.collections,
                                        color: const Color(0xFFD4A574),
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Choose Cover',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              InkWell(
                                onTap: () => _pickCustomCover(
                                  customCoverPath,
                                  selectedCover,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFD4A574,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFD4A574,
                                      ).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.upload_file,
                                        color: const Color(0xFFD4A574),
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        'Upload Custom',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ElevatedButton(
                      onPressed: () => _updateBook(
                        book,
                        nameController.text,
                        authorController.text,
                        customCoverPath.value ?? selectedCover.value,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 12.h,
                        ),
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateBook(
    Book book,
    String name,
    String author,
    String cover,
  ) async {
    if (name.trim().isEmpty) {
      errorToast('Please enter book name');
      return;
    }

    try {
      Get.back();
      isLoading.value = true;

      final updatedBook = book.copyWith(
        name: name.trim(),
        author: author.trim().isEmpty ? null : author.trim(),
        cover: cover,
        updateTime: DateTime.now(),
      );

      final success = await db.updateBook(updatedBook);
      if (success) {
        await loadBooks();
        successToast('Book updated successfully');
      } else {
        errorToast('Failed to update book');
      }
    } catch (e) {
      errorToast('Failed to update book: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _confirmDeleteBook(Book book) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C1810),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.red.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: Colors.red.shade400,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Delete Book',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  'Are you sure you want to delete "${book.name}"?\n\nThis will also delete all chapters, characters, and other related data. This action cannot be undone.',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _deleteBook(book);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 12.h,
                        ),
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteBook(Book book) async {
    try {
      isLoading.value = true;
      final success = await db.deleteBook(book.id);
      if (success) {
        await loadBooks();
        successToast('Book deleted successfully');
      } else {
        errorToast('Failed to delete book');
      }
    } catch (e) {
      errorToast('Failed to delete book: $e');
    } finally {
      isLoading.value = false;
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

  String formatUpdateTime(DateTime updateTime) {
    final now = DateTime.now();
    final difference = now.difference(updateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return getDateString(updateTime);
    }
  }

  void _showCoverPicker(RxString selectedCover, Rxn<String> customCoverPath) {
    final presetCovers = [
      'assets/cover/1.jpg',
      'assets/cover/2.webp',
      'assets/cover/3.webp',
      'assets/cover/4.webp',
      'assets/cover/5.jpg',
      'assets/cover/6.jpg',
      'assets/cover/7.jpg',
      'assets/cover/8.jpg',
      'assets/cover/9.png',
    ];

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2C1810),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFFD4A574).withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Book Cover',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4A574),
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                height: 400.h,
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: presetCovers.length,
                  itemBuilder: (context, index) {
                    final cover = presetCovers[index];
                    return Obx(
                      () => GestureDetector(
                        onTap: () {
                          selectedCover.value = cover;
                          customCoverPath.value = null;
                          Get.back();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: selectedCover.value == cover
                                  ? const Color(0xFFD4A574)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: Image.asset(cover, fit: BoxFit.cover),
                          ),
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

  Future<void> _pickCustomCover(
    Rxn<String> customCoverPath,
    RxString selectedCover,
  ) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1500,
        imageQuality: 85,
      );

      if (image != null) {
        customCoverPath.value = image.path;
        selectedCover.value =
            image.path; // Update selected cover to custom path
      }
    } catch (e) {
      errorToast('Failed to pick image: $e');
    }
  }
}
