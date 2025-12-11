import 'package:get/get.dart';

import 'select_records_logic.dart';

class SelectRecordsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectRecordsLogic());
  }
}