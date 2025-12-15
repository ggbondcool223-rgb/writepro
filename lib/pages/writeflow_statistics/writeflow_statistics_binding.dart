import 'package:get/get.dart';
import 'writeflow_statistics_logic.dart';

class WriteflowStatisticsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowStatisticsLogic());
  }
}
