import 'package:get/get.dart';
import 'writeflow_bookshelf_logic.dart';

class WriteflowBookshelfBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowBookshelfLogic());
  }
}
