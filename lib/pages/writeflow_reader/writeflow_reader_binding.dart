import 'package:get/get.dart';
import 'writeflow_reader_logic.dart';

class WriteflowReaderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowReaderLogic());
  }
}
