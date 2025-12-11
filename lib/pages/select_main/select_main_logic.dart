import 'dart:async';

import 'package:bottom_picker/bottom_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:random_select/db_select/db_select.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:random_select/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clipboard/clipboard.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';

enum ProjectStyle {
  waiting,
  running,
}

enum AnimationType {
  simple,
  rotate,
  scale,
  bounce,
  pulse,
}

class SelectMainLogic extends GetxController {
  DBSelect dbSelect = Get.find();

  final AudioPlayer player = AudioPlayer();

  var bgColor = const Color(0xff4c61d5).obs;

  var fontSize = 47.obs;

  var style = ProjectStyle.waiting.obs;

  final secondItems = [1, 2, 3, 4, 5, 6];
  final gearshiftItems = [200, 160, 120, 80, 60, 40];

  bool audio = true;
  var second = 1.obs;

  var animationType = AnimationType.simple.obs;

  var animationValue = 0.0.obs;

  ProjectEntity? projectEntity;
  var currentProjectName = ''.obs;
  var currentProjectContent = ''.obs;

  Timer? _timer;
  Timer? _animationTimer;

  var statistics = <String, int>{}.obs;
  var showStatistics = false.obs;

  startTimer() {
    if (projectEntity == null) {
      Fluttertoast.showToast(msg: 'Please select project');
      return;
    }
    style.value = ProjectStyle.running;
    if (audio) {
      playSound();
    }
    // Haptic feedback
    Vibration.vibrate(duration: 50);
    
    if (animationType.value != AnimationType.simple) {
      _animationTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
        animationValue.value = (animationValue.value + 0.1) % (2 * 3.14159);
      });
    }
    _availableItems = _getAvailableItems();
    if (_availableItems.isEmpty) {
      Fluttertoast.showToast(msg: 'No available items');
      return;
    }
    var index = 0;
    _timer = Timer.periodic(
        Duration(milliseconds: gearshiftItems[second.value - 1]), (timer) {
      if (projectEntity!.useWeight) {
        currentProjectContent.value = _selectWithWeight(_availableItems);
      } else {
        index = (index + 1) % _availableItems.length;
        currentProjectContent.value = _availableItems[index];
      }
    });
  }

  List<String> _availableItems = [];

  List<String> _getAvailableItems() {
    if (projectEntity == null) return [];
    var items = List<String>.from(projectEntity!.list);
    if (projectEntity!.excludeRecentCount > 0) {
      dbSelect.getRecentRecordsByProject(
        projectEntity!.name,
        projectEntity!.excludeRecentCount,
      ).then((recentRecords) {
        final recentContents = recentRecords.map((r) => r.content).toSet();
        _availableItems = items.where((item) => !recentContents.contains(item)).toList();
        if (_availableItems.isEmpty) {
          _availableItems = items;
        }
      });
      return items;
    }
    return items;
  }

  String _selectWithWeight(List<String> items) {
    if (projectEntity == null || projectEntity!.weights == null) {
      return items.isNotEmpty ? items[0] : '';
    }
    final weights = projectEntity!.weights!;
    final totalWeight = items.fold<int>(
      0,
      (sum, item) => sum + (weights[item] ?? 1),
    );
    if (totalWeight == 0) return items.isNotEmpty ? items[0] : '';
    final randomValue = DateTime.now().millisecondsSinceEpoch % totalWeight;
    var random = randomValue;
    for (var item in items) {
      final weight = weights[item] ?? 1;
      if (random < weight) {
        return item;
      }
      random -= weight;
    }
    return items.isNotEmpty ? items[0] : '';
  }

  stopTimer() async {
    _timer?.cancel();
    _timer = null;
    _animationTimer?.cancel();
    _animationTimer = null;
    style.value = ProjectStyle.waiting;
    stopSound();
    animationValue.value = 0.0;
    await dbSelect.insertRecords(RecordEntity(
        id: 0,
        createdTime: DateTime.now(),
        name: currentProjectName.value,
        content: currentProjectContent.value));
    showData();
  }

  void onlyStopTimer() {
    _timer?.cancel();
    _timer = null;
    _animationTimer?.cancel();
    _animationTimer = null;
    style.value = ProjectStyle.waiting;
    stopSound();
    animationValue.value = 0.0;
  }

  void playSound() {
    player.seek(Duration.zero);
    player.play();
  }

  void stopSound() {
    player.stop();
  }

  void selectSecond() {
    BottomPicker(
      pickerTitle: const Text(''),
      items: secondItems.map((e) => Text(e.toString())).toList(),
      onSubmit: (index) async {
        second.value = secondItems[index];
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setInt('second', second.value);
        _timer?.cancel();
        _timer = null;
        style.value = ProjectStyle.waiting;
        stopSound();
      },
    ).show(Get.context!);
  }

  showData() async {
    Get.dialog(AlertDialog(
      title: Text(
        currentProjectName.value,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bgColor.value.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              currentProjectContent.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: bgColor.value,
              ),
            ),
          ),
          const SizedBox(height: 15),
          FutureBuilder<Map<String, int>>(
            future: dbSelect.getRecordStatistics(currentProjectName.value),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.containsKey(currentProjectContent.value)) {
                final count = snapshot.data![currentProjectContent.value]!;
                return Text(
                  'Selected $count time${count > 1 ? 's' : ''} before',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Get.back();
          },
          child: const Text(
            'OK',
            style: TextStyle(color: Colors.black),
          ),
        ),
        TextButton(
          onPressed: () {
            Get.back();
            shareResult();
          },
          child: Text(
            'Share',
            style: TextStyle(color: bgColor.value),
          ),
        ),
      ],
    ));
  }

  Future<void> loadStatistics() async {
    if (projectEntity != null) {
      statistics.value = await dbSelect.getRecordStatistics(projectEntity!.name);
    }
  }

  void toggleStatistics() {
    showStatistics.value = !showStatistics.value;
    if (showStatistics.value) {
      loadStatistics();
    }
  }

  void shareResult() {
    if (currentProjectContent.value.isEmpty || currentProjectName.value.isEmpty) {
      Fluttertoast.showToast(msg: 'No result to share');
      return;
    }
    Get.dialog(AlertDialog(
      title: const Text('Share Result'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bgColor.value.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  currentProjectName.value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: bgColor.value,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  currentProjectContent.value,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: bgColor.value,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            final text = '${currentProjectName.value}: ${currentProjectContent.value}';
            await FlutterClipboard.copy(text);
            Fluttertoast.showToast(msg: 'Copied to clipboard');
            Get.back();
          },
          child: const Text('Copy'),
        ),
        TextButton(
          onPressed: () async {
            final text = '🎲 ${currentProjectName.value}\n\n✨ ${currentProjectContent.value}\n\n#随机选择 #RandomSelect';
            await Share.share(text);
            Get.back();
          },
          child: const Text('Share'),
        ),
      ],
    ));
  }

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    if (primaryColorIndex == -1) {
      // Custom color
      final customColorHex = prefs.getString('customColor');
      if (customColorHex != null && customColorHex.isNotEmpty) {
        try {
          bgColor.value = Color(int.parse(customColorHex.substring(1), radix: 16) + 0xFF000000);
        } catch (e) {
          bgColor.value = colorList[0];
        }
      } else {
        bgColor.value = colorList[0];
      }
    } else {
      bgColor.value = colorList[primaryColorIndex.clamp(0, colorList.length - 1)];
    }
    audio = prefs.getBool('audio') ?? true;
    second.value = prefs.getInt('second') ?? 1;
    fontSize.value = prefs.getInt('fontSize') ?? 47;
    final animationIndex = prefs.getInt('animationType') ?? 0;
    animationType.value = AnimationType.values[animationIndex.clamp(0, AnimationType.values.length - 1)];
  }

  void changeAnimationType() async {
    final currentIndex = AnimationType.values.indexOf(animationType.value);
    final nextIndex = (currentIndex + 1) % AnimationType.values.length;
    animationType.value = AnimationType.values[nextIndex];
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('animationType', nextIndex);
  }

  @override
  void onInit() async {
    await player.setAudioSource(AudioSource.asset('assets/sound.mp3'));
    await player.setLoopMode(LoopMode.one);
    getSetting();
    loadStatistics();
    super.onInit();
  }

  @override
  void onClose() {
    _timer?.cancel();
    _animationTimer?.cancel();
    player.dispose();
    super.onClose();
  }
}
