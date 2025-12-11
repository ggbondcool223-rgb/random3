import 'package:get/get.dart';

import 'select_setting_logic.dart';

class SelectSettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectSettingLogic());
  }
}