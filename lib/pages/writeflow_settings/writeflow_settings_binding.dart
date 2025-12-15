import 'package:get/get.dart';
import 'writeflow_settings_logic.dart';

class WriteflowSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WriteflowSettingsLogic());
  }
}
