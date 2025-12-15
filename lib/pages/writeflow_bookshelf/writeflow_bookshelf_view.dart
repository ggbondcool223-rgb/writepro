import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/components/writeflow_floating_button.dart';
import 'writeflow_bookshelf_logic.dart';

class WriteflowBookshelfView extends GetView<WriteflowBookshelfLogic> {
  const WriteflowBookshelfView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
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
              _buildHeader(),
              _buildBookCount(),
              Expanded(child: _buildBookList()),
            ],
          ),
        ),
      ),
      floatingActionButton: Stack(
        children: [WriteflowFloatingButton(onPressed: controller.onNewBookTap)],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
            ).createShader(bounds),
            child: Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: Text(
                'Writeflow',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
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
            onSelected: (value) {
              switch (value) {
                case 'new_book':
                  controller.onNewBookTap();
                  break;
                case 'sort':
                  controller.showSortOptions();
                  break;
                case 'toggle_view':
                  controller.toggleViewMode();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'new_book',
                child: Row(
                  children: [
                    Icon(
                      Icons.add_box_outlined,
                      color: const Color(0xFFD4A574),
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'New Book',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'toggle_view',
                child: Obx(
                  () => Row(
                    children: [
                      Icon(
                        controller.isGridMode.value
                            ? Icons.view_list
                            : Icons.grid_view,
                        color: const Color(0xFFD4A574),
                        size: 20.sp,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        controller.isGridMode.value
                            ? 'List Mode'
                            : 'Bookshelf Mode',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuItem<String>(
                value: 'sort',
                child: Row(
                  children: [
                    Icon(
                      Icons.sort,
                      color: const Color(0xFFD4A574),
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Sort Books',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookList() {
    return Obx(() {
      if (controller.isLoading.value && controller.books.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.books.isEmpty) {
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
                  Icons.book_outlined,
                  size: 52.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
                SizedBox(height: 16.h),
                Text(
                  'No books yet',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white.withOpacity(0.7),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Tap the button below to create your first book.',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (controller.isGridMode.value) {
        return _buildBookshelfGrid();
      } else {
        return _buildBookListView();
      }
    });
  }

  Widget _buildBookListView() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      itemCount: controller.books.length,
      itemBuilder: (context, index) {
        final book = controller.books[index];
        return _buildBookCard(book);
      },
    );
  }

  Widget _buildBookshelfGrid() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.65,
      ),
      itemCount: controller.books.length,
      itemBuilder: (context, index) {
        final book = controller.books[index];
        return _buildBookGridItem(book);
      },
    );
  }

  Widget _buildBookGridItem(book) {
    return GestureDetector(
      onTap: () => controller.onBookTap(book.id),
      onLongPress: () => controller.onBookMenuTap(book),
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF3d2a1f).withOpacity(0.8),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFF3d2a1f),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8.r),
                    topRight: Radius.circular(8.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8.r),
                    topRight: Radius.circular(8.r),
                  ),
                  child: book.cover != null
                      ? Image.asset(book.cover, fit: BoxFit.cover)
                      : Container(
                          color: Colors.grey.shade800,
                          child: Icon(Icons.book, color: Colors.grey.shade600),
                        ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 8.h, 4.w, 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.name,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${book.chapterCount} Chapters',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.onBookMenuTap(book),
                        child: Container(
                          child: Icon(
                            Icons.more_vert,
                            color: Colors.grey.shade400,
                            size: 18.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(book) {
    return GestureDetector(
      onTap: () => controller.onBookTap(book.id),
      onLongPress: () => controller.onBookMenuTap(book),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Color(0xFF3d2a1f).withOpacity(0.8),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80.w,
              height: 100.h,
              decoration: BoxDecoration(
                color: Color(0xFF3d2a1f),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: book.cover != null
                    ? Image.asset(book.cover, fit: BoxFit.fitHeight)
                    : Container(
                        color: Colors.grey.shade800,
                        child: Icon(Icons.book, color: Colors.grey.shade600),
                      ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.name,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (book.author != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      book.author!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      _buildQuickTag('${book.chapterCount} Chapters'),
                      SizedBox(width: 8.w),
                      _buildQuickTag(
                        '${_formatWordCount(book.wordCount)} words',
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Updated ${controller.formatUpdateTime(book.updateTime)}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => controller.onBookMenuTap(book),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.more_vert,
                  color: Colors.grey.shade400,
                  size: 20.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCount() {
    return Obx(
      () => Container(
        padding: EdgeInsets.only(left: 20.w, bottom: 4.h),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'All ${controller.books.length} Books',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey.shade400,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickTag(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: const Color(0xFFD4A574).withOpacity(0.3),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.sp,
          color: const Color.fromARGB(255, 242, 182, 118),
        ),
      ),
    );
  }

  String _formatWordCount(int count) {
    return count.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
