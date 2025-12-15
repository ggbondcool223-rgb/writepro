import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:write_flow/pages/writeflow_calendar/writeflow_calendar_view.dart';
import '../writeflow_bookshelf/writeflow_bookshelf_view.dart';
import '../writeflow_settings/writeflow_settings_view.dart';
import 'writeflow_tab_logic.dart';

class WriteflowTabView extends GetView<WriteflowTabLogic> {
  const WriteflowTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const WriteflowBookshelfView(),
      const WriteflowCalendarView(),
      const WriteflowSettingsView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF2C1810),
          selectedItemColor: const Color(0xFFD4A574),
          unselectedItemColor: Colors.grey.shade500,
          selectedFontSize: 12.sp,
          unselectedFontSize: 11.sp,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
          items: [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Icon(Icons.book, size: 24.sp),
              ),
              label: 'Shelf',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Icon(Icons.calendar_today, size: 24.sp),
              ),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Icon(Icons.settings, size: 24.sp),
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
