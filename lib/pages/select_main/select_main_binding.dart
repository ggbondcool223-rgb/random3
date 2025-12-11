import 'package:get/get.dart';

import 'select_main_logic.dart';

class SelectMainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectMainLogic());
  }
}