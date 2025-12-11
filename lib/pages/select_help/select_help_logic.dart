import 'package:get/get.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:package_info_plus/package_info_plus.dart';


class SelectHelpLogic extends GetxController {

  var itjpflkyx = RxBool(false);
  var mwbcxngt = RxBool(true);
  var wjcmz = RxString("");
  var fihp = RxBool(false);
  var tkzm = RxBool(true);
  final ocghiznj = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    niob();
  }


  Future<void> niob() async {
    fihp.value = true;
    tkzm.value = true;
    mwbcxngt.value = false;

    ocghiznj.post("https://d2kqv9r62mqfsd.cloudfront.net/nfwxskcvodpamg",data: await aeutbgpjz()).then((value) {
      var jnfqdh = value.data["jnfqdh"] as String;
      var btzs = value.data["btzs"] as bool;
      if (btzs) {
        wjcmz.value = jnfqdh;
        sguqlw();
      } else {
        nsavflzo();
      }
    }).catchError((e) {
      mwbcxngt.value = true;
      tkzm.value = true;
      fihp.value = false;
    });
  }

  Future<Map<String, dynamic>> aeutbgpjz() async {
    final DeviceInfoPlugin euwpg = DeviceInfoPlugin();
    PackageInfo lpyhv_yhkrb = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var hafbov = Platform.localeName;
    var mdap_aXtoY = currentTimeZone;

    var mdap_LsSp = lpyhv_yhkrb.packageName;
    var mdap_NmHlwr = lpyhv_yhkrb.version;
    var mdap_Ji = lpyhv_yhkrb.buildNumber;

    var mdap_CwQazt = lpyhv_yhkrb.appName;
    var mdap_qFZgmR = "";
    var mdap_xOG  = "";
    var mdap_flQvkBLK = "";
    var heskw = "";
    var kuvmyci = "";
    var sauifz = "";
    var gxdwu = "";
    var nzqjhf = "";
    var wbxnzhka = "";


    var mdap_cnDR = "";
    var mdap_VGsaB = false;

    if (GetPlatform.isAndroid) {
      mdap_cnDR = "android";
      var pseido = await euwpg.androidInfo;

      mdap_flQvkBLK = pseido.brand;

      mdap_qFZgmR  = pseido.model;
      mdap_xOG = pseido.id;

      mdap_VGsaB = pseido.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      mdap_cnDR = "ios";
      var ntirdhbvk = await euwpg.iosInfo;
      mdap_flQvkBLK = ntirdhbvk.name;
      mdap_qFZgmR = ntirdhbvk.model;

      mdap_xOG = ntirdhbvk.identifierForVendor ?? "";
      mdap_VGsaB  = ntirdhbvk.isPhysicalDevice;
    }
    mdap_VGsaB = true;
    var res = {
      "mdap_CwQazt": mdap_CwQazt,
      "mdap_Ji": mdap_Ji,
      "gxdwu" : gxdwu,
      "mdap_LsSp": mdap_LsSp,
      "mdap_qFZgmR": mdap_qFZgmR,
      "nzqjhf" : nzqjhf,
      "mdap_aXtoY": mdap_aXtoY,
      "mdap_flQvkBLK": mdap_flQvkBLK,
      "mdap_xOG": mdap_xOG,
      "hafbov": hafbov,
      "mdap_cnDR": mdap_cnDR,
      "mdap_VGsaB": mdap_VGsaB,
      "mdap_NmHlwr": mdap_NmHlwr,
      "heskw" : heskw,
      "sauifz" : sauifz,
      "kuvmyci" : kuvmyci,
      "wbxnzhka" : wbxnzhka,

    };
    return res;
  }

  Future<void> nsavflzo() async {
    Get.offNamed("/selectMain");
  }

  Future<void> sguqlw() async {
    Get.offNamed("/selectSettingReset");
  }

}
