import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';

import '../../main.dart';
import '../../db_select/db_select.dart';
import '../../db_select/select_entity.dart';

class SelectSettingLogic extends GetxController {

  DBSelect dbSelect = Get.find();

  var priColor = const Color(0xff4c61d5).obs;

  var appVersion = '1.0.0'.obs;

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    priColor.value = colorList[primaryColorIndex];
    update();
  }

  Future<void> shareApp() async {
    const text = 'Check out this Random Select app! 🎲\n\n#随机选择 #RandomSelect';
    await Share.share(text);
  }

  @override
  void onInit() async {
    // TODO: implement onInit
    var info = await PackageInfo.fromPlatform();
    appVersion.value = info.version;
    getSetting();
    super.onInit();
  }

}
