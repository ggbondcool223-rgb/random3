import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:random_select/pages/add_select/select_text_field.dart';
import 'package:styled_widget/styled_widget.dart';

import 'add_select_logic.dart';

class AddSelectPage extends GetView<AddSelectLogic> {
  void _showAddCategoryDialog(BuildContext context) {
    final categoryController = TextEditingController();
    Get.dialog(AlertDialog(
      title: const Text('Add Category'),
      content: TextField(
        controller: categoryController,
        decoration: const InputDecoration(
          labelText: 'Category Name',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (categoryController.text.trim().isNotEmpty) {
              controller.addCategory(categoryController.text.trim());
              Get.back();
            }
          },
          child: const Text('Add'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddSelectLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Add'),
          backgroundColor: controller.priColor.value,
          actions: [
            const Text(
              'Save',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ).marginOnly(right: 20).gestures(onTap: () {
              controller.save();
            })
          ],
        ),
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: <Widget>[
                  const SizedBox(
                    height: 20,
                  ),
                  <Widget>[
                    const Text(
                      'Use Template',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, size: 20),
                      onPressed: () {
                        Get.toNamed('/templateManage')?.then((_) {
                          controller.update();
                        });
                      },
                      tooltip: 'Manage Templates',
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: <Widget>[
                          ...controller.templates.map((template) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              margin: const EdgeInsets.only(right: 8),
                              child: Text(
                                template.name,
                                style: const TextStyle(fontSize: 12),
                              ),
                            )
                                .decorated(
                                color: const Color(0xfff0f0f0),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xffd1d1d1)))
                                .gestures(onTap: () {
                              controller.useTemplate(template);
                            });
                          }).toList(),
                        ].toRow(),
                      ),
                    ),
                  ].toRow().marginSymmetric(horizontal: 15),
                  const SizedBox(
                    height: 15,
                  ),
                  <Widget>[
                    const Text(
                      'Name',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: SelectTextField(
                              value: controller.name,
                              maxLength: 30,
                              onChange: (v) {
                                controller.name = v;
                              }),
                        ).decorated(
                            color: const Color(0xfffafafa),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xffd1d1d1))))
                  ].toRow().marginSymmetric(horizontal: 15),
                  Divider(
                    height: 25,
                    color: Colors.grey.shade300,
                  ),
                  <Widget>[
                    const Text(
                      'Prize Contents',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    const Expanded(
                        child: Text(
                          '1 item per line',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ))
                  ].toRow().marginSymmetric(horizontal: 15),
                  const SizedBox(
                    height: 10,
                  ),
                  <Widget>[
                    const Text(
                      'Paste from Clipboard',
                      style: TextStyle(
                          color: Colors.blue, fontSize: 12),
                    ).marginOnly(left: 15).gestures(onTap: () {
                      controller.pasteFromClipboard();
                    }),
                  ].toRow(),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    child: SelectTextField(
                        value: controller.content,
                        maxLength: 200,
                        maxLines: 8,
                        textInputAction: TextInputAction.newline,
                        keyboardType: TextInputType.multiline,
                        onChange: (v) {
                          controller.content = v;
                        }),
                  )
                      .decorated(
                      color: const Color(0xfffafafa),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xffd1d1d1)))
                      .marginSymmetric(horizontal: 15),
                  const SizedBox(height: 15),
                  <Widget>[
                    const Text(
                      'Advanced Options',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ].toRow().marginSymmetric(horizontal: 15),
                  const SizedBox(height: 10),
                  <Widget>[
                    const Text(
                      'Category',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Obx(() => DropdownButton<String>(
                        value: controller.selectedCategory.value.isEmpty
                            ? null
                            : controller.selectedCategory.value,
                        hint: const Text('Select or enter category'),
                        isExpanded: true,
                        items: [
                          ...controller.allCategories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            );
                          }),
                          const DropdownMenuItem(
                            value: '__new__',
                            child: Text('+ Add New Category'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == '__new__') {
                            _showAddCategoryDialog(context);
                          } else {
                            controller.selectedCategory.value = value ?? '';
                            controller.update();
                          }
                        },
                      )),
                    ),
                  ].toRow().marginSymmetric(horizontal: 15),
                  const SizedBox(height: 10),
                  <Widget>[
                    const Expanded(
                      child: Text(
                        'Use Weight Mode',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                    Obx(() => Switch(
                      value: controller.useWeight.value,
                      onChanged: (v) {
                        controller.toggleWeightMode();
                      },
                    )),
                  ].toRow().marginSymmetric(horizontal: 15),
                  GetBuilder<AddSelectLogic>(
                    builder: (_) {
                      if (!controller.useWeight.value) {
                        return const SizedBox.shrink();
                      }
                      final items = controller.content
                          .split('\n')
                          .where((e) => e.trim().isNotEmpty)
                          .toList();
                      return Column(
                        children: items.map((item) {
                          return <Widget>[
                            Expanded(
                              child: Text(
                                item,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            Text(
                              'Weight: ${controller.weights[item] ?? 1}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove, size: 20),
                              onPressed: () {
                                final current = controller.weights[item] ?? 1;
                                controller.setWeight(item, current - 1);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 20),
                              onPressed: () {
                                final current = controller.weights[item] ?? 1;
                                controller.setWeight(item, current + 1);
                              },
                            ),
                          ].toRow().marginSymmetric(horizontal: 15, vertical: 5);
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  <Widget>[
                    const Expanded(
                      child: Text(
                        'Exclude Recent Selections',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                    Obx(() => DropdownButton<int>(
                      value: controller.excludeRecentCount.value,
                      items: [0, 1, 2, 3, 5, 10].map((count) {
                        return DropdownMenuItem(
                          value: count,
                          child: Text(count.toString()),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          controller.setExcludeRecentCount(v);
                        }
                      },
                    )),
                  ].toRow().marginSymmetric(horizontal: 15),
                  const SizedBox(height: 10),
                  GetBuilder<AddSelectLogic>(
                    builder: (_) {
                      final itemCount = controller.content
                          .split('\n')
                          .where((e) => e.trim().isNotEmpty)
                          .length;
                      return Text(
                        'Total Items: $itemCount',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ).marginSymmetric(horizontal: 15);
                    },
                  )
                ].toColumn(),
              )),
        ),
      );
    });
  }
}
