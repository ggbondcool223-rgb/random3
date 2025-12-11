import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:styled_widget/styled_widget.dart';

import 'select_main_logic.dart';

class SelectMainPage extends GetView<SelectMainLogic> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        backgroundColor: controller.bgColor.value,
        appBar: AppBar(
          title: Text(controller.currentProjectName.value),
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: <Widget>[
            const Text(
              'More',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ).marginOnly(left: 20).gestures(onTap: () {
              controller.onlyStopTimer();
              Get.toNamed('/selectSetting')?.then((_) {
                controller.getSetting();
              });
            }),
            IconButton(
              icon: const Icon(Icons.animation, color: Colors.white),
              onPressed: () {
                controller.changeAnimationType();
              },
              tooltip: 'Change Animation',
            ),
          ].toRow(mainAxisSize: MainAxisSize.min),
          leadingWidth: 110,
          actions: [
            IconButton(
              icon: const Icon(Icons.share, color: Colors.white),
              onPressed: () {
                controller.shareResult();
              },
              tooltip: 'Share Result',
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart, color: Colors.white),
              onPressed: () {
                if (controller.projectEntity != null) {
                  Get.toNamed('/statisticsDetail', arguments: controller.projectEntity!.name);
                } else {
                  controller.toggleStatistics();
                }
              },
              tooltip: 'Statistics',
            ),
            const Text(
              'Replace',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ).marginOnly(right: 20).gestures(onTap: () {
              controller.onlyStopTimer();
              Get.toNamed('/selectList',
                      arguments: controller.projectEntity)
                  ?.then((v) {
                if (v != null) {
                  controller.projectEntity = v;
                  controller.currentProjectName.value =
                      controller.projectEntity?.name ?? '';
                  controller.loadStatistics();
                  controller.update();
                }
              });
            })
          ],
        ),
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: SafeArea(
              child: <Widget>[
            Expanded(
                child: <Widget>[
              Image.asset(
                'assets/bg.png',
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
              Obx(() {
                Widget textWidget = Text(
                  controller.style.value == ProjectStyle.waiting
                      ? 'Prepare'
                      : controller.currentProjectContent.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: controller.fontSize.value.toDouble(),
                      fontWeight: FontWeight.bold,
                      color: controller.style.value == ProjectStyle.waiting
                          ? Colors.white.withAlpha(50)
                          : Colors.white),
                );

                if (controller.style.value == ProjectStyle.running) {
                  switch (controller.animationType.value) {
                    case AnimationType.rotate:
                      return Transform.rotate(
                        angle: controller.animationValue.value,
                        child: textWidget,
                      );
                    case AnimationType.scale:
                      final scale = 0.9 + (0.2 * (0.5 + 0.5 * (controller.animationValue.value / (2 * 3.14159))));
                      return Transform.scale(
                        scale: scale,
                        child: textWidget,
                      );
                    case AnimationType.bounce:
                      final bounceValue = (controller.animationValue.value / (2 * 3.14159)) * 2 - 1;
                      final bounce = bounceValue < 0 ? -bounceValue : bounceValue;
                      return Transform.translate(
                        offset: Offset(0, -20 * bounce),
                        child: textWidget,
                      );
                    case AnimationType.pulse:
                      final pulse = 1.0 + 0.15 * (0.5 + 0.5 * (controller.animationValue.value / (2 * 3.14159)));
                      return Transform.scale(
                        scale: pulse,
                        child: Opacity(
                          opacity: 0.7 + 0.3 * (0.5 + 0.5 * (controller.animationValue.value / (2 * 3.14159))),
                          child: textWidget,
                        ),
                      );
                    case AnimationType.simple:
                    default:
                      return textWidget;
                  }
                }
                return textWidget;
              })
            ].toStack(alignment: Alignment.center)),
            <Widget>[
              Container(
                width: 100,
                height: 54,
                child: <Widget>[
                  Obx(() {
                    return Text(
                      controller.second.value.toString(),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    );
                  }),
                  const SizedBox(
                    width: 10,
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  )
                ].toRow(mainAxisAlignment: MainAxisAlignment.center),
              )
                  .decorated(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(27))
                  .gestures(onTap: () {
                controller.selectSecond();
              }),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                  child: Container(
                height: 54,
                child: <Widget>[
                  Obx(() {
                    return Icon(
                      controller.style.value == ProjectStyle.waiting
                          ? Icons.play_circle
                          : Icons.pause_circle,
                      color: controller.bgColor.value,
                      size: 22,
                    );
                  }),
                  const SizedBox(
                    width: 10,
                  ),
                  Obx(() {
                    return Text(
                      controller.style.value == ProjectStyle.waiting
                          ? 'Start'
                          : 'Pause',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: controller.bgColor.value),
                    );
                  }),
                ].toRow(mainAxisAlignment: MainAxisAlignment.center),
              )
                      .decorated(
                          borderRadius: BorderRadius.circular(27),
                          gradient: const LinearGradient(
                              colors: [Colors.white, Color(0xffd8deff)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter)).gestures(onTap: () {
                        if (controller.style.value == ProjectStyle.waiting) {
                          controller.startTimer();
                        } else {
                          controller.stopTimer();
                        }
                  }))
            ].toRow().marginSymmetric(horizontal: 15),
            Obx(() {
              if (!controller.showStatistics.value || controller.statistics.isEmpty) {
                return const SizedBox.shrink();
              }
              final sortedStats = controller.statistics.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              final total = controller.statistics.values.fold<int>(0, (sum, count) => sum + count);
              
              return Container(
                margin: const EdgeInsets.all(15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Selection Statistics',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          'Total: $total',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    // Simple bar chart visualization
                    ...sortedStats.take(5).map((entry) {
                      final percentage = total > 0 ? (entry.value / total) : 0.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${entry.value} (${(percentage * 100).toStringAsFixed(1)}%)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: controller.bgColor.value,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percentage,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(controller.bgColor.value),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    if (sortedStats.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '... and ${sortedStats.length - 5} more',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ].toColumn()),
        ),
      );
    });
  }
}
