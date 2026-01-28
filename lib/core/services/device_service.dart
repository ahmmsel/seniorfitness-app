import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class DeviceService {
  static final DeviceService _instance = DeviceService._internal();
  factory DeviceService() => _instance;
  DeviceService._internal();

  final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();

  /// Get device name in format: android-Pixel-7 or ios-iPhone-14
  Future<String> getDeviceName() async {
    try {
      if (kIsWeb) {
        final webInfo = await _deviceInfoPlugin.webBrowserInfo;
        return 'web-${webInfo.browserName}';
      } else if (Platform.isAndroid) {
        final androidInfo = await _deviceInfoPlugin.androidInfo;
        final brand = androidInfo.brand.toLowerCase();
        final model = androidInfo.model;
        return 'android-$brand-$model'.replaceAll(' ', '-');
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfoPlugin.iosInfo;
        final model = iosInfo.model;
        return 'ios-$model'.replaceAll(' ', '-');
      } else if (Platform.isMacOS) {
        final macInfo = await _deviceInfoPlugin.macOsInfo;
        return 'macos-${macInfo.model}'.replaceAll(' ', '-');
      } else {
        return 'flutter-device';
      }
    } catch (e) {
      return 'flutter-device';
    }
  }
}
