import 'package:get/get.dart';
import 'writeflow_outline_logic.dart';

class WriteflowOutlineBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowOutlineLogic());
  }
}
