import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';

import 'select_records_logic.dart';

class SelectRecordsPage extends GetView<SelectRecordsLogic> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectRecordsLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('History records'),
          backgroundColor: controller.priColor.value,
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () {
                controller.showSearchDialog();
              },
            ),
            const Text(
              'Clean',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ).marginOnly(right: 20).gestures(onTap: (){
              controller.cleanAllData();
            })
          ],
        ),
        body: Obx(() {
          if (controller.searchQuery.isNotEmpty || controller.filterDate != null) {
            final filteredList = controller.getFilteredList();
            return filteredList.isEmpty
                ? const Center(
                    child: Text('No records found'),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filteredList.length,
                    itemBuilder: (_, index) {
                      final entity = filteredList[index];
                      return <Widget>[
                        <Widget>[
                          <Widget>[
                            Text(
                              entity.name,
                              style: const TextStyle(color: Color(0xff464646)),
                            ),
                            Text(
                              entity.createdTimeStr,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                          ].toColumn(
                              crossAxisAlignment: CrossAxisAlignment.start),
                          Expanded(
                            child: Text(
                              entity.content.replaceAll('"', ''),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          )
                        ].toRow().marginSymmetric(horizontal: 15),
                        Divider(
                          height: 20,
                          color: Colors.grey.shade300,
                        )
                      ].toColumn(crossAxisAlignment: CrossAxisAlignment.start);
                    });
          }
          return controller.list.isEmpty
              ? const Center(
                  child: Text('No records'),
                )
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: controller.list.length,
                  itemBuilder: (_, index) {
                    final entity = controller.list[index];
                    return <Widget>[
                      <Widget>[
                        <Widget>[
                          Text(
                            entity.name,
                            style: const TextStyle(color: Color(0xff464646)),
                          ),
                          Text(
                            entity.createdTimeStr,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ].toColumn(
                            crossAxisAlignment: CrossAxisAlignment.start),
                        Expanded(
                          child: Text(
                            entity.content.replaceAll('"', ''),
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        )
                      ].toRow().marginSymmetric(horizontal: 15),
                      Divider(
                        height: 20,
                        color: Colors.grey.shade300,
                      )
                    ].toColumn(crossAxisAlignment: CrossAxisAlignment.start);
                  });
        }),
      );
    });
  }
}
