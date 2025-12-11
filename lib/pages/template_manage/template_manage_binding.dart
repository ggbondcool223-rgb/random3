import 'package:get/get.dart';
import 'template_manage_logic.dart';

class TemplateManageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TemplateManageLogic());
  }
}

