import 'package:get/get.dart';

import 'select_help_logic.dart';

class SelectHelpBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      SelectHelpLogic(),
      permanent: true,
    );
  }
}
