import 'package:get/get.dart';
import 'writeflow_tab_logic.dart';

class WriteflowTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowTabLogic());
  }
}
