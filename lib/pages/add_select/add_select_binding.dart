import 'package:get/get.dart';

import 'add_select_logic.dart';

class AddSelectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddSelectLogic());
  }
}