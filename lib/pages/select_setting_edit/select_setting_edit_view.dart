import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:random_select/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:styled_widget/styled_widget.dart';

import 'select_setting_edit_logic.dart';

class SelectSettingEditPage extends GetView<SelectSettingEditLogic> {
  void _showColorPicker(BuildContext context) {
    final colorController = TextEditingController(
      text: controller.customColorHex.value.isNotEmpty
          ? controller.customColorHex.value
          : '#${colorNameList[controller.primaryColorIndex]}',
    );
    
    Get.dialog(AlertDialog(
      title: const Text('Select Color'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: colorController,
            decoration: const InputDecoration(
              labelText: 'Hex Color (e.g., #4C61D5)',
              border: OutlineInputBorder(),
              prefixText: '#',
            ),
            maxLength: 6,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]')),
            ],
            onChanged: (value) {
              if (value.length == 6) {
                controller.setCustomColor('#$value');
              }
            },
          ),
          const SizedBox(height: 16),
          const Text('Or select from presets:'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: colorList.asMap().entries.map((entry) {
              final index = entry.key;
              final color = entry.value;
              return GestureDetector(
                onTap: () async {
                  final SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('primaryColor', index);
                  controller.primaryColorIndex = index;
                  controller.priColor.value = color;
                  controller.customColorHex.value = '';
                  await prefs.remove('customColor');
                  controller.update();
                  Get.back();
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: controller.primaryColorIndex == index
                          ? Colors.black
                          : Colors.grey,
                      width: 2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (colorController.text.length == 6) {
              controller.setCustomColor('#${colorController.text}');
              Get.back();
            }
          },
          child: const Text('OK'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectSettingEditLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Setting'),
          backgroundColor: controller.priColor.value,
        ),
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: <Widget>[
                  <Widget>[
                    const Text(
                      'Font size',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight
                          .bold),
                    ),
                    Expanded(
                        child: SliderTheme(
                            data: SliderThemeData(
                                activeTrackColor: controller.priColor.value,
                                inactiveTrackColor: Colors.grey.shade300,
                                thumbColor: controller.priColor.value),
                            child: Obx(() {
                              return Slider(
                                  value: controller.fontSize.value,
                                  min: 30,
                                  max: 70,
                                  onChanged: (v) async {
                                    controller.fontSize.value = v;
                                    final SharedPreferences prefs = await SharedPreferences
                                        .getInstance();
                                    await prefs.setInt('fontSize', v.toInt());
                                  });
                            }))),
                    Obx(() {
                      return Text(
                        controller.fontSize.value.toStringAsFixed(0),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      );
                    })
                  ]
                      .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
                      .marginSymmetric(horizontal: 15),
                  <Widget>[
                    const Text(
                      'Sound',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight
                          .bold),
                    ),
                    Obx(() {
                      return Switch(
                          value: controller.audio.value,
                          activeTrackColor: Colors.green,
                          onChanged: (v) async {
                            controller.audio.value = v;
                            final SharedPreferences prefs = await SharedPreferences
                                .getInstance();
                            await prefs.setBool('audio', v);
                          });
                    })
                  ]
                      .toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween)
                      .marginSymmetric(horizontal: 15),
                  <Widget>[
                    const Text(
                      'Primary color',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight
                          .bold),
                    ),
                    const SizedBox(
                      width: 20,
                    ),
                    Expanded(
                        child: Container(
                          height: 37,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: <Widget>[
                            Obx(() => Text(
                              controller.customColorHex.value.isNotEmpty
                                  ? controller.customColorHex.value
                                  : '#${colorNameList[controller.primaryColorIndex]}',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            )),
                            const Icon(
                              Icons.keyboard_arrow_right,
                              size: 25,
                              color: Colors.grey,
                            )
                          ].toRow(mainAxisAlignment: MainAxisAlignment
                              .spaceBetween),
                        )
                            .decorated(
                            color: const Color(0xfffafafa),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xffd1d1d1)))
                            .gestures(onTap: () {
                          _showColorPicker(context);
                        }))
                  ].toRow().marginSymmetric(horizontal: 15),
                ].toColumn(
                    separator: Divider(
                      height: 15,
                      color: Colors.grey.shade300,
                    )),
              )),
        ),
      );
    });
  }
}
