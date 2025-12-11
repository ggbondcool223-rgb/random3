import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'select_help_logic.dart';

class SelectHelpView extends GetView<SelectHelpLogic> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Obx(
          () => controller.tkzm.value
              ? CircularProgressIndicator(color: Colors.blue[800])
              : buildError(),
        ),
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () {
              controller.niob();
            },
            icon: const Icon(
              Icons.restart_alt,
              size: 50,
            ),
          ),
        ],
      ),
    );
  }
}
