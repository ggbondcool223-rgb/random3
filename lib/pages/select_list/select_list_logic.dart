import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../db_select/db_select.dart';
import '../../main.dart';

class SelectListLogic extends GetxController {

  DBSelect dbSelect = Get.find();

  ProjectEntity? selectProjectEntity = Get.arguments;

  var priColor = const Color(0xff4c61d5).obs;

  var list = <ProjectEntity>[].obs;
  var allCategories = <String>[].obs;
  var selectedCategory = ''.obs;

  getData() async {
    allCategories.value = await dbSelect.getAllCategories();
    allCategories.insert(0, 'All');
    await applyFilter();
  }

  applyFilter() async {
    if (selectedCategory.value.isEmpty || selectedCategory.value == 'All') {
      list.value = await dbSelect.getProjectAllData();
    } else {
      list.value = await dbSelect.getProjectsByCategory(selectedCategory.value);
    }
  }

  void setCategory(String? category) {
    selectedCategory.value = category ?? 'All';
    applyFilter();
  }

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    priColor.value = colorList[primaryColorIndex];
    update();
  }

  deleteProject(ProjectEntity entity) async {
    if (entity.id == selectProjectEntity?.id) {
      Fluttertoast.showToast(msg: 'It cannot be deleted when it is currently selected.');
      return;
    }
    await dbSelect.deleteProject(entity.id);
    await getData();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    getData();
    getSetting();
    super.onInit();
  }

}
