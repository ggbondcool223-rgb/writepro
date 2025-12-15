import 'package:get/get.dart';
import 'writeflow_calendar_logic.dart';

class WriteflowCalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowCalendarLogic());
  }
}
