import 'package:get/get.dart';

import 'select_list_logic.dart';

class SelectListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectListLogic());
  }
}