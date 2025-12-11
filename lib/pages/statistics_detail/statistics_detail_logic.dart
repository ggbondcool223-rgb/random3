import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:random_select/db_select/db_select.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';

class StatisticsDetailLogic extends GetxController {
  DBSelect dbSelect = Get.find();

  final String projectName;
  var priColor = const Color(0xff4c61d5).obs;
  var statistics = <String, int>{}.obs;
  var isLoading = true.obs;
  bool isPieShow = false;

  StatisticsDetailLogic({required this.projectName});

  @override
  void onInit() {
    super.onInit();
    getSetting();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    isLoading.value = true;
    try {
      statistics.value = await dbSelect.getRecordStatistics(projectName);
    } catch (e) {
      statistics.value = {};
    } finally {
      isLoading.value = false;
    }
  }

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    if (primaryColorIndex == -1) {
      final customColorHex = prefs.getString('customColor');
      if (customColorHex != null && customColorHex.isNotEmpty) {
        try {
          priColor.value = Color(int.parse(customColorHex.substring(1), radix: 16) + 0xFF000000);
        } catch (e) {
          priColor.value = colorList[0];
        }
      } else {
        priColor.value = colorList[0];
      }
    } else {
      priColor.value = colorList[primaryColorIndex.clamp(0, colorList.length - 1)];
    }
    update();
  }
}

