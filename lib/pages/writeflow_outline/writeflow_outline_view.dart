import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/db_writeflow/db_writeflow_entity.dart';
import 'writeflow_outline_logic.dart';

class WriteflowOutlineView extends GetView<WriteflowOutlineLogic> {
  const WriteflowOutlineView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(
        title: const Text('Outline'),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: const Color(0xFFD4A574), size: 24.sp),
            onPressed: controller.onAddOutlineTap,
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
              Expanded(child: _buildOutlineList()),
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
              'Total ${controller.totalOutlineCount} Categories',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlineList() {
    return Obx(() {
      if (controller.isLoading.value && controller.categories.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.categories.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.category_outlined,
                size: 64.sp,
                color: Colors.white.withOpacity(0.7),
              ),
              SizedBox(height: 16.h),
              Text(
                'No outline categories yet',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Tap + to create your first category',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 24.w).copyWith(bottom: 120.h),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final item = controller.categories[index];
          return _CategorySection(category: item, controller: controller);
        },
      );
    });
  }
}

class _CategorySection extends StatefulWidget {
  final SettingCategory category;
  final WriteflowOutlineLogic controller;

  const _CategorySection({required this.category, required this.controller});

  @override
  State<_CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<_CategorySection> {
  late bool isExpanded;

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.getSettingsForCategory(
      widget.category.id,
    );
    isExpanded = settings.isNotEmpty;
  }

  void _toggleExpanded() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  Color get categoryColor {
    if (widget.category.color != null) {
      try {
        return Color(int.parse(widget.category.color!));
      } catch (e) {
        return const Color(0xFFD4A574);
      }
    }
    return const Color(0xFFD4A574);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _toggleExpanded,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    children: [
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_right,
                        color: const Color(0xFFD4A574),
                        size: 22.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        widget.category.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: categoryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => widget.controller.onAddSettingTap(widget.category),
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Icon(
                  Icons.add,
                  color: const Color(0xFFD4A574),
                  size: 18.sp,
                ),
              ),
            ),
          ],
        ),
        if (isExpanded) _buildSettingsList(),
      ],
    );
  }

  Widget _buildSettingsList() {
    return Obx(() {
      final settings = widget.controller.getSettingsForCategory(
        widget.category.id,
      );

      if (settings.isEmpty) {
        return Padding(
          padding: EdgeInsets.only(left: 32.w, bottom: 12.h),
          child: Text(
            'No settings yet',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white.withOpacity(0.5),
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      }

      return Column(
        children: settings
            .map((setting) => _buildSettingItem(setting))
            .toList(),
      );
    });
  }

  Widget _buildSettingItem(Setting setting) {
    final borderColor = categoryColor;

    return Container(
      margin: EdgeInsets.only(left: 32.w, bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        border: Border(left: BorderSide(color: borderColor, width: 3)),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(12.r),
          bottomRight: Radius.circular(12.r),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  setting.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (setting.content != null && setting.content!.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    setting.content!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          GestureDetector(
            onTap: () => widget.controller.confirmDeleteSetting(setting),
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
}
