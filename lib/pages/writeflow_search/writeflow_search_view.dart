import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'writeflow_search_logic.dart';

class WriteflowSearchView extends GetView<WriteflowSearchLogic> {
  const WriteflowSearchView({super.key});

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
              _buildSearchBar(),
              Expanded(child: _buildSearchResults()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
            ).createShader(bounds),
            child: Text(
              'Search',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: TextField(
        controller: controller.searchController,
        style: TextStyle(color: Colors.white, fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: 'Search books, chapters, characters...',
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.white.withOpacity(0.7),
            size: 20.sp,
          ),
          filled: true,
          fillColor: const Color(0xFF3d2a1f),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: Colors.grey.shade700),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: Colors.grey.shade700),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFFD4A574)),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
        ),
        onChanged: controller.onSearch,
      ),
    );
  }

  Widget _buildSearchResults() {
    return Obx(() {
      if (controller.isSearching.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.searchText.isEmpty) {
        return _buildSearchHistory();
      }

      if (controller.searchResults.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64.sp, color: Colors.grey.shade700),
              SizedBox(height: 16.h),
              Text(
                'No results found',
                style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade400),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(24.w),
        itemCount: controller.searchResults.length,
        itemBuilder: (context, index) {
          final result = controller.searchResults[index];
          return _buildResultItem(result);
        },
      );
    });
  }

  Widget _buildSearchHistory() {
    return Obx(() {
      if (controller.searchHistory.isEmpty) {
        return Center(
          child: Container(
            width: 340.w,
            decoration: BoxDecoration(
              color: Color(0xFF3d2a1f).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search,
                  size: 64.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Search across all your books',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                SizedBox(height: 128.h),
              ],
            ),
          ),
        );
      }

      return ListView(
        padding: EdgeInsets.all(24.w),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade400,
                ),
              ),
              TextButton(
                onPressed: controller.clearHistory,
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFFD4A574),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...controller.searchHistory.map((query) => _buildHistoryItem(query)),
        ],
      );
    });
  }

  Widget _buildHistoryItem(String query) {
    return InkWell(
      onTap: () => controller.useHistoryItem(query),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            Icon(Icons.history, size: 16.sp, color: Colors.grey.shade500),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                query,
                style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(result) {
    IconData icon;
    String typeLabel;

    switch (result.type) {
      case 'chapter':
        icon = Icons.article;
        typeLabel = 'Chapter';
        break;
      case 'character':
        icon = Icons.person;
        typeLabel = 'Character';
        break;
      case 'inspiration':
        icon = Icons.lightbulb;
        typeLabel = 'Inspiration';
        break;
      default:
        icon = Icons.search;
        typeLabel = result.type;
    }

    return InkWell(
      onTap: () => controller.onResultTap(result),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFFD4A574), size: 16.sp),
                SizedBox(width: 8.w),
                Text(
                  typeLabel,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFFD4A574),
                  ),
                ),
                if (result.matchCount != null) ...[
                  const Spacer(),
                  Text(
                    '${result.matchCount} matches',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              result.title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (result.bookName != null) ...[
              SizedBox(height: 4.h),
              Text(
                result.bookName!,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
              ),
            ],
            SizedBox(height: 8.h),
            Text(
              result.preview,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade300),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
