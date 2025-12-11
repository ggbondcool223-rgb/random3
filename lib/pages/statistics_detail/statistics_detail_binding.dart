import 'package:get/get.dart';
import 'statistics_detail_logic.dart';

class StatisticsDetailBinding extends Bindings {
  @override
  void dependencies() {
    final projectName = Get.arguments as String? ?? '';
    Get.lazyPut(() => StatisticsDetailLogic(projectName: projectName));
  }
}

