import 'package:get/get.dart';
import 'writeflow_name_generator_logic.dart';

class WriteflowNameGeneratorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowNameGeneratorLogic());
  }
}
