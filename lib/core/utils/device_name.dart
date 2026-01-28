import 'package:flutter/foundation.dart';

String buildDeviceName() {
  final platformName = kIsWeb
      ? 'web'
      : defaultTargetPlatform.name.toLowerCase();
  return 'suniorfit-$platformName';
}
