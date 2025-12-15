import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'writeflow_calendar_logic.dart';

class WriteflowCalendarView extends GetView<WriteflowCalendarLogic> {
  const WriteflowCalendarView({super.key});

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
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 8.h),
              child: Column(
                children: [
                  _buildHeader(),
                  SizedBox(height: 24.h),
                  _buildStreakBanner(),
                  SizedBox(height: 24.h),
                  _buildStatsGrid(),
                  SizedBox(height: 24.h),
                  _buildHeatmap(),
                  SizedBox(height: 24.h),
                  _buildMotivationalMessage(),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
          ).createShader(bounds),
          child: Text(
            'Calendar',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        Obx(
          () => Row(
            children: [
              _buildToggleButton('Year', controller.viewMode.value == 'Year'),
              SizedBox(width: 8.w),
              _buildToggleButton('Month', controller.viewMode.value == 'Month'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton(String text, bool isActive) {
    return GestureDetector(
      onTap: () => controller.switchViewMode(text),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFD4A574) : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isActive ? const Color(0xFFD4A574) : Colors.grey.shade600,
            width: 1,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            color: isActive ? Colors.black : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }

  Widget _buildStreakBanner() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Text(
              '🔥 ${controller.streakDays} Days',
              style: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Continuous Writing Streak',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Obx(
      () => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 1.8,
        children: [
          _buildStatCard(
            '${_formatNumber(controller.wordsThisMonth.value)}',
            'Words This Month',
          ),
          _buildStatCard(
            '${_formatNumber(controller.averageDaily.value)}',
            'Average Daily',
          ),
          _buildStatCard(
            '${_formatNumber(controller.bestSingleDay.value)}',
            'Best Single Day',
          ),
          _buildStatCard(controller.peakHours.value, 'Peak Hours'),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF3d2a1f).withOpacity(0.8),
        border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
            ).createShader(bounds),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmap() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.yearDisplayText,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Color(0xFF3d2a1f).withOpacity(0.8),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                if (controller.viewMode.value == 'Year') _buildMonthLabels(),
                if (controller.viewMode.value == 'Year') SizedBox(height: 8.h),
                _buildHeatmapGrid(),
                SizedBox(height: 12.h),
                _buildHeatmapLegend(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthLabels() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov']
          .map(
            (month) => Text(
              month,
              style: TextStyle(fontSize: 10.sp, color: Colors.white),
            ),
          )
          .toList(),
    );
  }

  Widget _buildHeatmapGrid() {
    return Obx(() {
      final data = controller.heatmapDataList;
      final isMonthView = controller.viewMode.value == 'Month';
      final crossAxisCount = controller.viewMode.value == 'Year' ? 52 : 7;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 3.w,
          crossAxisSpacing: 3.h,
          childAspectRatio: 1,
        ),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final level = data[index];
          return Container(
            decoration: BoxDecoration(
              color: _getHeatmapColor(level),
              borderRadius: BorderRadius.circular(2.r),
            ),
            child: isMonthView
                ? Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : null,
          );
        },
      );
    });
  }

  Color _getHeatmapColor(int level) {
    switch (level) {
      case 0:
        return Colors.white.withOpacity(0.4);
      case 1:
        return const Color(0xFF00FFC2).withOpacity(0.4);
      case 2:
        return const Color(0xFF00FFC2).withOpacity(0.65);
      case 3:
        return const Color(0xFF00FFC2).withOpacity(0.85);
      case 4:
        return const Color(0xFFFFB84D);
      default:
        return Colors.white.withOpacity(0.12);
    }
  }

  Widget _buildHeatmapLegend() {
    return Row(
      children: [
        Text(
          'Less',
          style: TextStyle(fontSize: 10.sp, color: Colors.white),
        ),
        SizedBox(width: 8.w),
        ...List.generate(5, (index) {
          return Container(
            width: 12.w,
            height: 12.w,
            margin: EdgeInsets.only(right: 3.w),
            decoration: BoxDecoration(
              color: _getHeatmapColor(index),
              borderRadius: BorderRadius.circular(2.r),
            ),
          );
        }),
        SizedBox(width: 8.w),
        Text(
          'More',
          style: TextStyle(fontSize: 10.sp, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildMotivationalMessage() {
    return Obx(() {
      final daysWritten = controller.daysWrittenThisMonth;
      final totalDays = controller.daysInMonth;
      final remaining = totalDays - daysWritten;

      String message;
      if (daysWritten == totalDays) {
        message = 'Perfect! You\'ve written every day this month! 🏆';
      } else if (daysWritten >= totalDays * 0.8) {
        message =
            'You\'ve written $daysWritten days this month. Only $remaining days left to achieve perfect attendance!';
      } else if (daysWritten > 0) {
        message =
            'You\'ve written $daysWritten days this month. Keep going! 💪';
      } else {
        message = 'Start your writing journey today!';
      }

      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF3d2a1f).withOpacity(0.8),
          border: Border.all(color: const Color(0xFFD4A574).withOpacity(0.2)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Text(
              '💪 Keep Going!',
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
