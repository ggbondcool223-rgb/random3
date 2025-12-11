import 'package:flutter/material.dart';
import 'package:flutter_swipe_action_cell/core/cell.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';

import 'select_list_logic.dart';

class SelectListPage extends GetView<SelectListLogic> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectListLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Replace'),
          backgroundColor: controller.priColor.value,
          actions: [
            <Widget>[
              const Text(
                'Add',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const Icon(
                Icons.add_circle,
                color: Colors.white,
              ),
            ]
                .toRow(mainAxisSize: MainAxisSize.min)
                .marginOnly(right: 20)
                .gestures(onTap: () {
              Get.toNamed('/addSelect')?.then((v) {
                controller.getData();
              });
            })
          ],
        ),
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SafeArea(child: Obx(() {
            return Column(
              children: [
                if (controller.allCategories.length > 1)
                  Container(
                    height: 50,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: controller.allCategories.map((category) {
                          final isSelected =
                              controller.selectedCategory.value == category ||
                                  (controller.selectedCategory.value.isEmpty &&
                                      category == 'All');
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  controller.setCategory(
                                      category == 'All' ? null : category);
                                }
                              },
                              selectedColor:
                                  controller.priColor.value.withOpacity(0.3),
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? controller.priColor.value
                                    : Colors.grey[700],
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                Expanded(
                  child: controller.list.isEmpty
                      ? const Center(
                          child: Text(
                            'No Data',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 10),
                          itemCount: controller.list.length,
                          itemBuilder: (_, index) {
                            final entity = controller.list[index];
                            return SwipeActionCell(
                                key: ObjectKey(controller.list.indexOf(entity)),
                                trailingActions: <SwipeAction>[
                                  SwipeAction(
                                      performsFirstActionWithFullSwipe: true,
                                      title: "Delete",
                                      onTap: (CompletionHandler handler) async {
                                        controller.deleteProject(entity);
                                      },
                                      color: Colors.red),
                                ],
                                child: InkWell(
                                  onTap: () {
                                    controller.selectProjectEntity = entity;
                                    controller.update();
                                    Get.back(result: entity);
                                  },
                                  child: <Widget>[
                                    <Widget>[
                                      <Widget>[
                                        Text(
                                          entity.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        <Widget>[
                                          Text(
                                            'Count: ${entity.list.length}',
                                            style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12),
                                          ),
                                          if (entity.category != null &&
                                              entity.category!.isNotEmpty)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                  left: 8, top: 2),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: controller.priColor.value
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                entity.category!,
                                                style: TextStyle(
                                                  color:
                                                      controller.priColor.value,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                        ].toRow(),
                                      ]
                                          .toColumn(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start)
                                          .marginSymmetric(horizontal: 15),
                                      Divider(
                                        height: 30,
                                        color: Colors.grey.shade300,
                                      )
                                    ].toColumn(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start),
                                    Visibility(
                                      visible:
                                          controller.selectProjectEntity?.id ==
                                              entity.id,
                                      child: const Icon(
                                        Icons.check_circle,
                                        size: 30,
                                        color: Color(0xffffa700),
                                      ).marginOnly(right: 20, bottom: 20),
                                    )
                                  ].toStack(alignment: Alignment.centerRight),
                                ));
                          }),
                ),
              ],
            );
          })),
        ),
      );
    });
  }
}
