import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:random_select/db_select/select_template.dart';
import '../../main.dart';

class CustomTemplate {
  int? id;
  String name;
  List<String> items;
  DateTime createdTime;

  CustomTemplate({
    this.id,
    required this.name,
    required this.items,
    required this.createdTime,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'items': items,
      'createdTime': createdTime.toIso8601String(),
    };
  }

  factory CustomTemplate.fromJson(Map<String, dynamic> json) {
    return CustomTemplate(
      id: json['id'] as int?,
      name: json['name'] as String,
      items: List<String>.from(json['items'] as List),
      createdTime: DateTime.parse(json['createdTime'] as String),
    );
  }

  SelectTemplate toSelectTemplate() {
    return SelectTemplate(name: name, items: items);
  }
}

class TemplateManageLogic extends GetxController {
  var priColor = const Color(0xff4c61d5).obs;
  var templates = <CustomTemplate>[].obs;
  final builtInTemplates = TemplateData.getTemplates();

  @override
  void onInit() {
    super.onInit();
    getSetting();
    loadTemplates();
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

  Future<void> loadTemplates() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final templatesJson = prefs.getString('custom_templates');
      if (templatesJson != null && templatesJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(templatesJson);
        templates.value = decoded.map((json) {
          try {
            return CustomTemplate.fromJson(json as Map<String, dynamic>);
          } catch (e) {
            return null;
          }
        }).whereType<CustomTemplate>().toList();
      } else {
        templates.value = [];
      }
    } catch (e) {
      templates.value = [];
    }
  }

  Future<void> saveTemplates() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final templatesJson = jsonEncode(templates.map((t) => t.toJson()).toList());
      await prefs.setString('custom_templates', templatesJson);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed to save templates');
    }
  }

  void showAddTemplateDialog({CustomTemplate? template}) {
    final nameController = TextEditingController(text: template?.name ?? '');
    final itemsController = TextEditingController(text: template?.items.join('\n') ?? '');

    Get.dialog(AlertDialog(
      title: Text(template == null ? 'Create Template' : 'Edit Template'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Template Name',
                border: OutlineInputBorder(),
                hintText: 'e.g., My Favorite Foods',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: itemsController,
              decoration: const InputDecoration(
                labelText: 'Items (one per line)',
                border: OutlineInputBorder(),
                hintText: 'Item 1\nItem 2\nItem 3',
              ),
              maxLines: 8,
              keyboardType: TextInputType.multiline,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            final name = nameController.text.trim();
            final items = itemsController.text
                .split('\n')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();

            if (name.isEmpty) {
              Fluttertoast.showToast(msg: 'Please enter template name');
              return;
            }
            if (items.length < 2) {
              Fluttertoast.showToast(msg: 'Please enter at least 2 items');
              return;
            }

            if (template == null) {
              // Create new
              final newTemplate = CustomTemplate(
                id: templates.isEmpty ? 1 : (templates.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) + 1),
                name: name,
                items: items,
                createdTime: DateTime.now(),
              );
              templates.add(newTemplate);
            } else {
              // Update existing
              final index = templates.indexWhere((t) => t.id == template.id);
              if (index != -1) {
                templates[index] = CustomTemplate(
                  id: template.id,
                  name: name,
                  items: items,
                  createdTime: template.createdTime,
                );
              }
            }
            await saveTemplates();
            update();
            Get.back();
            Fluttertoast.showToast(msg: template == null ? 'Template created' : 'Template updated');
          },
          child: const Text('Save'),
        ),
      ],
    ));
  }

  void editTemplate(CustomTemplate template) {
    showAddTemplateDialog(template: template);
  }

  Future<void> deleteTemplate(int id) async {
    Get.dialog(AlertDialog(
      title: const Text('Delete Template'),
      content: const Text('Are you sure you want to delete this template?'),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            templates.removeWhere((t) => t.id == id);
            await saveTemplates();
            update();
            Get.back();
            Fluttertoast.showToast(msg: 'Template deleted');
          },
          child: const Text(
            'Delete',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ));
  }

  void useTemplate(dynamic template) {
    SelectTemplate selectTemplate;
    if (template is CustomTemplate) {
      selectTemplate = template.toSelectTemplate();
    } else {
      selectTemplate = template as SelectTemplate;
    }
    Get.back();
    Get.toNamed('/addSelect', arguments: selectTemplate)?.then((_) {
      loadTemplates();
    });
  }
}

