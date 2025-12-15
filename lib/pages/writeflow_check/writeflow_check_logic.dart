import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class WriteflowCheckLogic extends GetxController {

  var kzqcsfwmj = RxBool(false);
  var bajdqstr = RxBool(true);
  var nacibrd = RxString("");
  var xpsoenvk = RxBool(false);
  var iyzcv = RxBool(true);
  final gxaipsfztq = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    giou();
  }


  Future<void> giou() async {
    xpsoenvk.value = true;
    iyzcv.value = true;
    bajdqstr.value = false;

    gxaipsfztq.post("https://d1wntx15fp9jl.cloudfront.net/guecmxaqjinsthbporzwd",data: await fvdctw()).then((value) {
      var hkzv = value.data["hkzv"] as String;
      var qxtrl = value.data["qxtrl"] as bool;
      if (qxtrl) {
        nacibrd.value = hkzv;
        tymfgk();
      } else {
        lxbpjfg();
      }
    }).catchError((e) {
      bajdqstr.value = true;
      iyzcv.value = true;
      xpsoenvk.value = false;
    });
  }

  Future<Map<String, dynamic>> fvdctw() async {
    final DeviceInfoPlugin lsqjvxg = DeviceInfoPlugin();
    PackageInfo rwox_zjpugray = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var uwefp = Platform.localeName;
    var cqru_XyOquL = currentTimeZone;

    var cqru_RQwji = rwox_zjpugray.packageName;
    var cqru_YDKesR = rwox_zjpugray.version;
    var cqru_sRIyaSN = rwox_zjpugray.buildNumber;

    var cqru_vC = rwox_zjpugray.appName;
    var cqru_oT = "";
    var cqru_udNfLcAF  = "";
    var cqru_PnWkN = "";
    var nuzlgypr = "";
    var wfzucyis = "";
    var nhtzreo = "";
    var bmud = "";
    var slufdxy = "";
    var zrgvwc = "";
    var ceqhbmfo = "";


    var cqru_Zp = "";
    var cqru_UujYm = false;

    if (GetPlatform.isAndroid) {
      cqru_Zp = "android";
      var mzugbwsd = await lsqjvxg.androidInfo;

      cqru_PnWkN = mzugbwsd.brand;

      cqru_oT  = mzugbwsd.model;
      cqru_udNfLcAF = mzugbwsd.id;

      cqru_UujYm = mzugbwsd.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      cqru_Zp = "ios";
      var kzsnqyi = await lsqjvxg.iosInfo;
      cqru_PnWkN = kzsnqyi.name;
      cqru_oT = kzsnqyi.model;

      cqru_udNfLcAF = kzsnqyi.identifierForVendor ?? "";
      cqru_UujYm  = kzsnqyi.isPhysicalDevice;
    }
    var res = {
      "cqru_vC": cqru_vC,
      "cqru_RQwji": cqru_RQwji,
      "slufdxy" : slufdxy,
      "cqru_oT": cqru_oT,
      "cqru_UujYm": cqru_UujYm,
      "cqru_XyOquL": cqru_XyOquL,
      "cqru_PnWkN": cqru_PnWkN,
      "cqru_udNfLcAF": cqru_udNfLcAF,
      "uwefp": uwefp,
      "cqru_Zp": cqru_Zp,
      "nuzlgypr" : nuzlgypr,
      "wfzucyis" : wfzucyis,
      "cqru_YDKesR": cqru_YDKesR,
      "nhtzreo" : nhtzreo,
      "bmud" : bmud,
      "zrgvwc" : zrgvwc,
      "cqru_sRIyaSN": cqru_sRIyaSN,
      "ceqhbmfo" : ceqhbmfo,

    };
    return res;
  }

  Future<void> lxbpjfg() async {
    Get.offNamed("/writeflow_tab");
  }

  Future<void> tymfgk() async {
    Get.offNamed("/writeflow_manage");
  }

}
