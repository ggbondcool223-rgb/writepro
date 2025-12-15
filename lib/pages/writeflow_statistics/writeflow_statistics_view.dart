import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'writeflow_statistics_logic.dart';
import '../../utils/index.dart';

class WriteflowStatisticsView extends GetView<WriteflowStatisticsLogic> {
  const WriteflowStatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C1810),
      appBar: AppBar(title: Text('Statistics')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C1810), Color(0xFF3d2a1f)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD4A574),
                      ),
                    );
                  }
                  return _buildContent();
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          _buildBookInfo(),
          SizedBox(height: 24.h),
          _buildWordCountChart(),
          SizedBox(height: 24.h),
          _buildQuickStats(),
          SizedBox(height: 24.h),
          _buildProgress(),
        ],
      ),
    );
  }

  Widget _buildBookInfo() {
    return Obx(() {
      final book = controller.book.value;
      if (book == null) return const SizedBox();

      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFD4A574).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.name,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem('Author', book.author ?? 'Unknown'),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Started',
                    getDateString(book.createTime),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Chapters',
                    '${controller.chapterCount.value} chapters',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Total Words',
                    controller.totalWords.value.toString(),
                    isHighlight: true,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.only(top: 16.h),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade700, width: 1),
                ),
              ),
              child: Column(
                children: [
                  _buildDetailItem(
                    Icons.circle,
                    'Main Text',
                    '${controller.totalWords.value} words',
                    const Color(0xFFFFB84D),
                  ),
                  SizedBox(height: 8.h),
                  _buildDetailItem(
                    Icons.circle,
                    'Outline',
                    '${controller.totalOutlineWords.value} words',
                    const Color(0xFFE8956C),
                  ),
                  SizedBox(height: 8.h),
                  _buildDetailItem(
                    Icons.lightbulb,
                    'Ideas',
                    '${controller.inspirationCount.value} items / ${controller.inspirationWords.value} words',
                    Colors.yellow.shade700,
                  ),
                  SizedBox(height: 8.h),
                  _buildDetailItem(
                    Icons.bookmark,
                    'Settings',
                    '${controller.settingCount.value} items / ${controller.settingWords.value} words',
                    Colors.blue.shade400,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoItem(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
        ),
        SizedBox(height: 4.h),
        isHighlight
            ? ShaderMask(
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
              )
            : Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ],
    );
  }

  Widget _buildDetailItem(
    IconData icon,
    String label,
    String value,
    Color iconColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 14.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildWordCountChart() {
    return Obx(() {
      final chapters = controller.chapters;
      if (chapters.isEmpty) {
        return const SizedBox();
      }

      final displayChapters = chapters.take(8).toList();

      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFD4A574).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Word Count by Chapter',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    SizedBox(width: 4.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.square,
                              color: const Color(0xFFFFB84D),
                              size: 12.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Main',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(width: 12.w),
                        Row(
                          children: [
                            Icon(
                              Icons.square,
                              color: const Color(0xFFE8956C),
                              size: 12.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Outline',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 200.h,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _getMaxY(displayChapters),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= displayChapters.length) {
                            return const SizedBox();
                          }
                          return Text(
                            'Ch${value.toInt() + 1}',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 10.sp,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40.w,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 10.sp,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.white.withOpacity(0.1),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(
                    displayChapters.length,
                    (index) => BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: displayChapters[index].wordCount.toDouble(),
                          color: const Color(0xFFFFB84D),
                          width: 12.w,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                        BarChartRodData(
                          toY: displayChapters[index].outlineCount.toDouble(),
                          color: const Color(0xFFE8956C),
                          width: 12.w,
                          borderRadius: BorderRadius.circular(2.r),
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
    });
  }

  double _getMaxY(List chapters) {
    if (chapters.isEmpty) return 5000;
    final maxWords = chapters.fold<int>(
      0,
      (max, chapter) => chapter.wordCount > max ? chapter.wordCount : max,
    );
    return (maxWords * 1.2).ceilToDouble();
  }

  Widget _buildQuickStats() {
    return Obx(
      () => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: 1.5,
        children: [
          _buildStatCard(
            '${controller.avgWordsPerChapter.value}',
            'Avg Words/Chapter',
          ),
          _buildStatCard('${controller.avgWordsPerDay.value}', 'Avg Words/Day'),
          _buildStatCard('${controller.characterCount.value}', 'Characters'),
          _buildStatCard('${controller.sceneCount.value}', 'Scenes'),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFD4A574).withOpacity(0.2),
          width: 1,
        ),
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
                fontSize: 24.sp,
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

  Widget _buildProgress() {
    return Obx(() {
      final progress = controller.progress.value.clamp(0.0, 1.0);
      final percentage = (progress * 100).toStringAsFixed(2);
      final remaining = controller.wordGoal.value - controller.totalWords.value;

      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFD4A574).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Writing Progress',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Target: ${controller.wordGoal.value} words',
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFFFB84D), Color(0xFFE8956C)],
                  ).createShader(bounds),
                  child: Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12.h,
                backgroundColor: Colors.grey.shade800,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFFFB84D),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14.sp,
                  color: Colors.grey.shade400,
                ),
                SizedBox(width: 4.w),
                Text(
                  remaining > 0
                      ? "You're ${remaining.abs()} words away from your goal!"
                      : "Congratulations! You've reached your goal!",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
