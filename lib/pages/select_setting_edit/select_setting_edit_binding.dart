import 'package:get/get.dart';

import 'select_setting_edit_logic.dart';

class SelectSettingEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectSettingEditLogic());
  }
}