import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:random_select/db_select/db_select.dart';
import 'package:random_select/pages/statistics_detail/statistics_detail_binding.dart';
import 'package:random_select/pages/statistics_detail/statistics_detail_view.dart';
import 'package:random_select/pages/template_manage/template_manage_binding.dart';
import 'package:random_select/pages/template_manage/template_manage_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:random_select/pages/add_select/add_select_binding.dart';
import 'package:random_select/pages/add_select/add_select_view.dart';
import 'package:random_select/pages/select_help/select_help_binding.dart';
import 'package:random_select/pages/select_help/select_help_view.dart';
import 'package:random_select/pages/select_list/select_list_binding.dart';
import 'package:random_select/pages/select_list/select_list_view.dart';
import 'package:random_select/pages/select_main/select_main_binding.dart';
import 'package:random_select/pages/select_main/select_main_view.dart';
import 'package:random_select/pages/select_records/select_records_binding.dart';
import 'package:random_select/pages/select_records/select_records_view.dart';
import 'package:random_select/pages/select_setting/select_setting_binding.dart';
import 'package:random_select/pages/select_setting/select_setting_reset.dart';
import 'package:random_select/pages/select_setting/select_setting_view.dart';
import 'package:random_select/pages/select_setting_edit/select_setting_edit_binding.dart';
import 'package:random_select/pages/select_setting_edit/select_setting_edit_view.dart';

Color primaryColor = const Color(0xff4c61d5);
Color bgColor = Colors.white;

List<Color> colorList = const [
  Color(0xff4c61d5),
  Color(0xfff44336),
  Color(0xff2196f3),
  Color(0xffffeb3b),
  Color(0xff4caf50),
];

List<String> colorNameList = const [
  '4C61D5',
  'F44336',
  '2196F3',
  'FFEB3B',
  '4CAF50',
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Get.putAsync(() => DBSelect().init());
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final primaryColorIndex = prefs.getInt('primaryColor');
  if (primaryColorIndex == null) {
    await prefs.setInt('primaryColor', 0);
    await prefs.setInt('fontSize', 60);
    await prefs.setBool('audio', true);
    await prefs.setInt('second', 1);
    await prefs.setInt('animationType', 0);
    await prefs.setBool('darkMode', false);
  }
  
  // Load custom color if set
  final customColorHex = prefs.getString('customColor');
  if (customColorHex != null && customColorHex.isNotEmpty && primaryColorIndex == -1) {
    try {
      primaryColor = Color(int.parse(customColorHex.substring(1), radix: 16) + 0xFF000000);
    } catch (e) {
      // Invalid color, use default
    }
  } else if (primaryColorIndex != null && primaryColorIndex >= 0) {
    primaryColor = colorList[primaryColorIndex.clamp(0, colorList.length - 1)];
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      getPages: Tala,
      initialRoute: '/',
      theme: ThemeData(
          useMaterial3: true,
          primaryColor: primaryColor,
          scaffoldBackgroundColor: bgColor,
          colorScheme: ColorScheme.light(
            primary: primaryColor,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: primaryColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            foregroundColor: Colors.white,
            centerTitle: true,
            titleTextStyle:const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 20,
            ),
          )),
    );
  }
}
List<GetPage<dynamic>> Tala = [
  GetPage(name: '/', page: () => SelectHelpView(), binding: SelectHelpBinding()),
  GetPage(name: '/selectMain', page: () => SelectMainPage(), binding: SelectMainBinding()),
  GetPage(name: '/addSelect', page: () => AddSelectPage(), binding: AddSelectBinding()),
  GetPage(name: '/selectList', page: () => SelectListPage(), binding: SelectListBinding()),
  GetPage(name: '/selectRecords', page: () => SelectRecordsPage(), binding: SelectRecordsBinding()),
  GetPage(name: '/selectSetting', page: () => SelectSettingPage(), binding: SelectSettingBinding()),
  GetPage(name: '/selectSettingEdit', page: () => SelectSettingEditPage(), binding: SelectSettingEditBinding()),
  GetPage(name: '/selectSettingReset', page: () => SelectSettingReset()),
  GetPage(name: '/statisticsDetail', page: () => StatisticsDetailPage(), binding: StatisticsDetailBinding()),
  GetPage(name: '/templateManage', page: () => TemplateManagePage(), binding: TemplateManageBinding()),
];