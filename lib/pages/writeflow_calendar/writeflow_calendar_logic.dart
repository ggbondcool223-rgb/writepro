import 'dart:convert';
import 'package:get/get.dart';
import '../../db_writeflow/db_writeflow.dart';
import '../../db_writeflow/db_writeflow_entity.dart';
import '../../utils/index.dart';

class WriteflowCalendarLogic extends GetxController {
  final String? bookId = Get.arguments?['bookId'];

  final streakDays = 0.obs;
  final wordsThisMonth = 0.obs;
  final averageDaily = 0.obs;
  final bestSingleDay = 0.obs;
  final peakHours = ''.obs;
  final isLoading = false.obs;
  final viewMode = 'Year'.obs; // 'Year' or 'Month'
  final currentYear = DateTime.now().year.obs;
  final currentMonth = DateTime.now().month.obs;

  final heatmapData = <String, int>{}.obs;
  final writingRecords = <WritingRecord>[].obs;

  WriteflowDatabase get db => Get.find<WriteflowDatabase>();

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      await Future.wait([_loadWritingRecords(), _loadStatistics()]);
    } catch (e) {
      errorToast('Failed to load calendar data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadWritingRecords() async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(const Duration(days: 365));

      final records = await db.getWritingRecords(
        bookId: bookId,
        startDate: getDateString(startDate),
        endDate: getDateString(now),
      );

      writingRecords.value = records;

      heatmapData.clear();
      for (final record in records) {
        heatmapData[record.date] = record.wordCount;
      }
    } catch (e) {}
  }

  Future<void> _loadStatistics() async {
    try {
      final continuous = await db.getContinuousWritingDays(bookId: bookId);
      streakDays.value = continuous;

      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final monthRecords = await db.getWritingRecords(
        bookId: bookId,
        startDate: getDateString(firstDayOfMonth),
        endDate: getDateString(now),
      );

      int totalWords = 0;
      int maxWords = 0;
      final hourCounts = <int, int>{};

      for (final record in monthRecords) {
        totalWords += record.wordCount;
        if (record.wordCount > maxWords) {
          maxWords = record.wordCount;
        }

        if (record.timeSlots != null) {
          final slots = _parseTimeSlots(record.timeSlots!);
          for (final slot in slots) {
            final hour = slot.start.hour;
            hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
          }
        }
      }

      wordsThisMonth.value = totalWords;

      if (monthRecords.isNotEmpty) {
        averageDaily.value = (totalWords / monthRecords.length).round();
      }

      int allTimeMax = 0;
      for (final record in writingRecords) {
        if (record.wordCount > allTimeMax) {
          allTimeMax = record.wordCount;
        }
      }
      bestSingleDay.value = allTimeMax;

      if (hourCounts.isNotEmpty) {
        final sortedHours = hourCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        if (sortedHours.isNotEmpty) {
          final peakHour = sortedHours.first.key;
          peakHours.value = '$peakHour:00-${peakHour + 2}:00';
        }
      }
    } catch (e) {}
  }

  List<TimeSlot> _parseTimeSlots(String slotsJson) {
    try {
      if (slotsJson.trim().startsWith('[')) {
        final List<dynamic> slots = jsonDecode(slotsJson);
        return slots
            .map((slot) {
              final parts = (slot as String).split('-');
              if (parts.length == 2) {
                return TimeSlot(
                  start: _parseTimeString(parts[0]),
                  end: _parseTimeString(parts[1]),
                );
              }
              return null;
            })
            .whereType<TimeSlot>()
            .toList();
      } else {
        final slots = slotsJson.split(',');
        return slots
            .map((slot) {
              final parts = slot.trim().split('-');
              if (parts.length == 2) {
                return TimeSlot(
                  start: _parseTimeString(parts[0]),
                  end: _parseTimeString(parts[1]),
                );
              }
              return null;
            })
            .whereType<TimeSlot>()
            .toList();
      }
    } catch (e) {
      return [];
    }
  }

  DateTime _parseTimeString(String timeStr) {
    final parts = timeStr.trim().split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      parts.length > 1 ? int.parse(parts[1]) : 0,
    );
  }

  int getHeatmapLevel(String date) {
    final wordCount = heatmapData[date] ?? 0;

    if (wordCount == 0) return 0;
    if (wordCount <= 500) return 1;
    if (wordCount <= 1500) return 2;
    if (wordCount <= 3000) return 3;
    return 4;
  }

  List<int> get heatmapDataList {
    final List<int> dataList = [];
    final now = DateTime.now();

    if (viewMode.value == 'Year') {
      final startDate = now.subtract(const Duration(days: 364));
      for (int i = 0; i < 364; i++) {
        final date = startDate.add(Duration(days: i));
        final dateStr = getDateString(date);
        dataList.add(getHeatmapLevel(dateStr));
      }
    } else {
      final lastDay = DateTime(currentYear.value, currentMonth.value + 1, 0);
      final daysInMonth = lastDay.day;

      for (int i = 1; i <= daysInMonth; i++) {
        final date = DateTime(currentYear.value, currentMonth.value, i);
        final dateStr = getDateString(date);
        dataList.add(getHeatmapLevel(dateStr));
      }
    }

    return dataList;
  }

  int getWordCount(String date) {
    return heatmapData[date] ?? 0;
  }

  Map<String, dynamic>? getDayDetail(String date) {
    final wordCount = getWordCount(date);

    if (wordCount == 0) {
      return null;
    }

    final record = writingRecords.firstWhereOrNull((r) => r.date == date);

    return {
      'date': date,
      'wordCount': wordCount,
      'duration': record?.duration ?? 0,
      'chapters': record?.chapters,
    };
  }

  String get motivationMessage {
    if (streakDays.value >= 30) {
      return 'Amazing! ${streakDays.value} days streak! 🏆';
    } else if (streakDays.value >= 7) {
      return '${streakDays.value} days streak! Keep going! 🎉';
    } else if (streakDays.value > 0) {
      return '${streakDays.value} days streak! You can do it! 💪';
    } else {
      final today = getDateString(DateTime.now());
      if (heatmapData.containsKey(today)) {
        return 'Great work today! Keep the momentum!';
      }
      return 'Start your writing streak today! 💪';
    }
  }

  int get daysWrittenThisMonth {
    final now = DateTime.now();
    int count = 0;

    for (final record in writingRecords) {
      final recordDate = DateTime.parse(record.date);
      if (recordDate.year == now.year &&
          recordDate.month == now.month &&
          record.wordCount > 0) {
        count++;
      }
    }

    return count;
  }

  int get daysInMonth {
    final now = DateTime.now();
    final lastDay = DateTime(now.year, now.month + 1, 0);
    return lastDay.day;
  }

  void switchViewMode(String mode) {
    if (viewMode.value != mode) {
      viewMode.value = mode;
    }
  }

  String get yearDisplayText {
    return '${currentYear.value} Activity';
  }
}

class TimeSlot {
  final DateTime start;
  final DateTime end;

  TimeSlot({required this.start, required this.end});
}
