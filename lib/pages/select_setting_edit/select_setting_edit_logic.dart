import 'package:bottom_picker/bottom_picker.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import '../../main.dart';

class SelectSettingEditLogic extends GetxController {

  var priColor = const Color(0xff4c61d5).obs;
  int primaryColorIndex = 0;
  var fontSize = 47.0.obs;
  var audio = true.obs;
  var isDarkMode = false.obs;
  var customColorHex = ''.obs;

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    priColor.value = colorList[primaryColorIndex];
    fontSize.value = (prefs.getInt('fontSize') ?? 47).toDouble();
    audio.value = prefs.getBool('audio') ?? true;
    isDarkMode.value = prefs.getBool('darkMode') ?? false;
    customColorHex.value = prefs.getString('customColor') ?? '';
    update();
  }

  void setCustomColor(String hex) async {
    if (hex.isNotEmpty && hex.startsWith('#')) {
      try {
        final color = Color(int.parse(hex.substring(1), radix: 16) + 0xFF000000);
        priColor.value = color;
        customColorHex.value = hex.toUpperCase();
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('customColor', hex.toUpperCase());
        await prefs.setInt('primaryColor', -1); // -1 means custom color
        update();
      } catch (e) {
        // Invalid color
      }
    }
  }

  selectPrimaryColor() async {
    BottomPicker(
      pickerTitle: const Text('Select Color'),
      items: colorNameList.map((e) => Text('#$e')).toList(),
      onSubmit: (index) async {
        primaryColorIndex = index;
        priColor.value = colorList[index];
        customColorHex.value = '';
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setInt('primaryColor', index);
        await prefs.remove('customColor');
        update();
      },
    ).show(Get.context!);
  }

  @override
  void onInit() {
    // TODO: implement onInit
    getSetting();
    super.onInit();
  }

}
