import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/db_writeflow/db_writeflow_entity.dart';
import 'package:write_flow/utils/index.dart';
import 'writeflow_inspiration_logic.dart';

class WriteflowInspirationView extends GetView<WriteflowInspirationLogic> {
  const WriteflowInspirationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        title: const Text('Inspiration'),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: const Color(0xFFD4A574), size: 24.sp),
            onPressed: controller.onAddInspirationTap,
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
          child: Column(
            children: [
              _buildStats(),
              Expanded(child: _buildInspirationList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(
            () => Text(
              'Total ${controller.inspirations.length} Ideas',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspirationList() {
    return Obx(() {
      if (controller.isLoading.value && controller.inspirations.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.inspirations.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lightbulb_outlined,
                size: 64.sp,
                color: Colors.white.withOpacity(0.7),
              ),
              SizedBox(height: 16.h),
              Text(
                'No inspirations yet',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Tap + to capture your ideas',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }

      final grouped = controller.groupedInspirations;
      final dateKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 24.w).copyWith(bottom: 120.h),
        itemCount: dateKeys.length,
        itemBuilder: (context, index) {
          final dateKey = dateKeys[index];
          final inspirations = grouped[dateKey]!;
          return _buildDateGroup(dateKey, inspirations);
        },
      );
    });
  }

  Widget _buildDateGroup(String date, List<Inspiration> inspirations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12.h, top: 8.h),
          child: Text(
            date,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFD4A574),
            ),
          ),
        ),
        ...inspirations.map(
          (inspiration) => _buildInspirationCard(inspiration),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildInspirationCard(Inspiration inspiration) {
    final tags = inspiration.tags != null
        ? _parseTags(inspiration.tags!)
        : <String>[];

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: const Border(
          left: BorderSide(color: Color(0xFFD4A574), width: 3),
        ),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(12.r),
          bottomRight: Radius.circular(12.r),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.editInspiration(inspiration),
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inspiration.content,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12.sp,
                        color: Colors.grey.shade500,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        extractDateFromDateTime(
                          inspiration.createTime.toString(),
                        ),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      if (tags.isNotEmpty) ...[
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Wrap(
                            spacing: 8.w,
                            runSpacing: 4.h,
                            children: [
                              ...tags
                                  .take(2)
                                  .map(
                                    (tag) => Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 2.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFD4A574,
                                        ).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: const Color(0xFFD4A574),
                                        ),
                                      ),
                                    ),
                                  ),
                              if (tags.length > 2)
                                Text(
                                  '+${tags.length - 2}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => controller.confirmDeleteInspiration(inspiration),
            child: Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red.shade300,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _parseTags(String tagsStr) {
    try {
      return tagsStr
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
    } catch (e) {
      return [];
    }
  }
}
