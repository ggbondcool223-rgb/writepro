import 'package:get/get.dart';
import 'writeflow_editor_logic.dart';

class WriteflowEditorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowEditorLogic());
  }
}
