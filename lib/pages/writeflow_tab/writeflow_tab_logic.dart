import 'package:get/get.dart';
import '../writeflow_bookshelf/writeflow_bookshelf_logic.dart';
import '../writeflow_calendar/writeflow_calendar_logic.dart';

class WriteflowTabLogic extends GetxController {
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;

    switch (index) {
      case 0: // Bookshelf
        try {
          final bookshelfLogic = Get.find<WriteflowBookshelfLogic>();
          bookshelfLogic.loadBooks();
        } catch (e) {}
        break;
      case 1: // Calendar
        try {
          final calendarLogic = Get.find<WriteflowCalendarLogic>();
          calendarLogic.loadData();
        } catch (e) {}
        break;
    }
  }
}
