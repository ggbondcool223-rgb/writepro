import 'package:get/get.dart';

import 'writeflow_check_logic.dart';

class WriteflowCheckBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      WriteflowCheckLogic(),
      permanent: true,
    );
  }
}
