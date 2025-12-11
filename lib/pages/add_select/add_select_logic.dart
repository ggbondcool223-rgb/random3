import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:random_select/db_select/db_select.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:random_select/db_select/select_template.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clipboard/clipboard.dart';

import '../../main.dart';

class AddSelectLogic extends GetxController {

  DBSelect dbSelect = Get.find();

  String name = '';
  String content = '';

  var priColor = const Color(0xff4c61d5).obs;

  List<SelectTemplate> templates = TemplateData.getTemplates();
  
  @override
  void onReady() {
    super.onReady();
    // Load custom templates if passed from template manage page
    final templateArg = Get.arguments;
    if (templateArg != null) {
      // Delay to ensure UI is ready
      Future.delayed(const Duration(milliseconds: 100), () {
        useTemplate(templateArg);
      });
    }
  }

  var useWeight = false.obs;
  Map<String, int> weights = {};
  var excludeRecentCount = 0.obs;
  var selectedCategory = ''.obs;
  var allCategories = <String>[].obs;

  save() async {
    FocusScope.of(Get.context!).requestFocus(FocusNode());
    if (name.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter name');
      return;
    }
    if (content.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter prize Contents');
      return;
    }
    final list = content.split('\n').where((e) => e.trim().isNotEmpty).toList();
    if (list.length < 2) {
      Fluttertoast.showToast(msg: 'Please enter at least two prizes');
      return;
    }
    Map<String, int>? weightMap = useWeight.value && weights.isNotEmpty ? weights : null;
    await dbSelect.insertProject(ProjectEntity(
      id: 0,
      createdTime: DateTime.now(),
      name: name,
      list: list,
      weights: weightMap,
      useWeight: useWeight.value,
      excludeRecentCount: excludeRecentCount.value,
      category: selectedCategory.value.isEmpty ? null : selectedCategory.value,
    ));
    Fluttertoast.showToast(msg: 'Save Success');
    Get.back();
  }

  void toggleWeightMode() {
    useWeight.value = !useWeight.value;
    if (useWeight.value) {
      final list = content.split('\n').where((e) => e.trim().isNotEmpty).toList();
      for (var item in list) {
        if (!weights.containsKey(item)) {
          weights[item] = 1;
        }
      }
    } else {
      weights.clear();
    }
    update();
  }

  void setWeight(String item, int weight) {
    weights[item] = weight.clamp(1, 10);
    update();
  }

  void setExcludeRecentCount(int count) {
    excludeRecentCount.value = count;
    update();
  }

  useTemplate(dynamic template) {
    SelectTemplate selectTemplate;
    if (template is SelectTemplate) {
      selectTemplate = template;
    } else {
      // Handle CustomTemplate if passed
      selectTemplate = SelectTemplate(
        name: template.name,
        items: template.items,
      );
    }
    name = selectTemplate.name;
    content = selectTemplate.items.join('\n');
    weights.clear();
    for (var item in selectTemplate.items) {
      weights[item] = 1;
    }
    update();
  }

  pasteFromClipboard() async {
    try {
      final clipboardData = await FlutterClipboard.paste();
      if (clipboardData.isNotEmpty) {
        final lines = clipboardData.split(RegExp(r'[\n\r,，;；]+'));
        if (lines.length > 1) {
          content = lines.where((line) => line.trim().isNotEmpty).join('\n');
        } else {
          content = clipboardData;
        }
        if (useWeight.value) {
          final list = content.split('\n').where((e) => e.trim().isNotEmpty).toList();
          for (var item in list) {
            if (!weights.containsKey(item)) {
              weights[item] = 1;
            }
          }
        }
        update();
        Fluttertoast.showToast(msg: 'Pasted from clipboard');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed to paste from clipboard');
    }
  }

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    priColor.value = colorList[primaryColorIndex];
    update();
  }

  void loadCategories() async {
    allCategories.value = await dbSelect.getAllCategories();
  }

  void addCategory(String category) {
    if (category.isNotEmpty && !allCategories.contains(category)) {
      allCategories.add(category);
      selectedCategory.value = category;
      update();
    }
  }

  @override
  void onInit() {
    getSetting();
    loadCategories();
    super.onInit();
  }

}
