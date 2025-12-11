import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';

import 'select_setting_logic.dart';

class SelectSettingPage extends GetView<SelectSettingLogic> {
  Widget _item(String title, IconData icon, VoidCallback? onTap, {Widget? trailing}) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: <Widget>[
        Icon(icon, color: Colors.grey, size: 22),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        trailing ?? const Icon(
          Icons.keyboard_arrow_right,
          color: Colors.grey,
          size: 25,
        ),
      ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
    )
        .decorated(
      color: Colors.white,
    )
        .gestures(onTap: onTap);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectSettingLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: controller.priColor.value,
          title: const Text('More'),
        ),
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SafeArea(
              child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: <Widget>[
              _item('History records', Icons.history, () {
                Get.toNamed('/selectRecords');
              }),
              _item('Setting', Icons.settings, () {
                Get.toNamed('/selectSettingEdit')?.then((_){
                  controller.getSetting();
                });
              }),
              _item('Share App', Icons.share, () {
                controller.shareApp();
              }),
              _item('Template Management', Icons.description, () {
                Get.toNamed('/templateManage');
              }),
              _item('App version', Icons.info, null, trailing: Obx(() {
                return Text(
                  controller.appVersion.value,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                );
              })),
            ].toColumn(
                separator: Divider(
              height: 1,
              color: Colors.grey.shade300,
            )),
          )),
        ),
      );
    });
  }
}
