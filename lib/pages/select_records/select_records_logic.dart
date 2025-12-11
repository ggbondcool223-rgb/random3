import 'package:get/get.dart';
import 'package:random_select/db_select/db_select.dart';
import 'package:random_select/db_select/select_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../main.dart';

class SelectRecordsLogic extends GetxController {

  DBSelect dbSelect = Get.find<DBSelect>();

  var list = <RecordEntity>[].obs;

  var priColor = const Color(0xff4c61d5).obs;

  var searchQuery = ''.obs;

  DateTime? filterDate;

  getData() async {
    list.value = await dbSelect.getRecordsAllData();
  }

  cleanAllData() async {
    Get.dialog(AlertDialog(
      title: const Text('Warm reminder'),
      content: const Text('Do you want to clean all records?'),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
          },
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.black),
          ),
        ),
        TextButton(
          onPressed: () async {
            await dbSelect.cleanRecordsData();
            await getData();
            Get.back();
          },
          child: const Text(
            'OK',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ));
  }

  showSearchDialog() {
    Get.dialog(AlertDialog(
      title: const Text('Search & Filter'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search by name or content',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                searchQuery.value = value;
                update();
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: Get.context!,
                  initialDate: filterDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  filterDate = date;
                  update();
                }
              },
              child: Text(filterDate == null
                  ? 'Select Date Filter'
                  : 'Date: ${DateFormat('yyyy-MM-dd').format(filterDate!)}'),
            ),
            if (filterDate != null || searchQuery.isNotEmpty)
              ElevatedButton(
                onPressed: () {
                  searchQuery.value = '';
                  filterDate = null;
                  update();
                },
                child: const Text('Clear Filter'),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
          },
          child: const Text('Close'),
        ),
      ],
    ));
  }

  List<RecordEntity> getFilteredList() {
    var filtered = list.toList();
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((item) {
        return item.name.toLowerCase().contains(query) ||
            item.content.toLowerCase().contains(query);
      }).toList();
    }
    if (filterDate != null) {
      filtered = filtered.where((item) {
        return item.createdTime.year == filterDate!.year &&
            item.createdTime.month == filterDate!.month &&
            item.createdTime.day == filterDate!.day;
      }).toList();
    }
    return filtered;
  }

  getSetting() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final primaryColorIndex = prefs.getInt('primaryColor') ?? 0;
    priColor.value = colorList[primaryColorIndex];
    update();
  }

  @override
  void onInit() {
    getData();
    getSetting();
    super.onInit();
  }

}
