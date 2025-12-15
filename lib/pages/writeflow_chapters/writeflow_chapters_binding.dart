import 'package:get/get.dart';
import 'writeflow_chapters_logic.dart';

class WriteflowChaptersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowChaptersLogic());
  }
}
