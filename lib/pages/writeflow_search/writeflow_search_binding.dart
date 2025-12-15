import 'package:get/get.dart';
import 'writeflow_search_logic.dart';

class WriteflowSearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowSearchLogic());
  }
}
