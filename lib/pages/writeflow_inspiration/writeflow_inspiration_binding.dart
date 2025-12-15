import 'package:get/get.dart';
import 'writeflow_inspiration_logic.dart';

class WriteflowInspirationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowInspirationLogic());
  }
}
