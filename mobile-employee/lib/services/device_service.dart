import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceSnapshot {
  const DeviceSnapshot({required this.uid, required this.platform, required this.info});

  final String uid;
  final String platform;
  final Map<String, dynamic> info;
}

class DeviceService {
  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  Future<DeviceSnapshot> snapshot() async {
    if (Platform.isAndroid) {
      final android = await _plugin.androidInfo;
      return DeviceSnapshot(
        uid: android.id,
        platform: 'android',
        info: {'brand': android.brand, 'model': android.model, 'sdk': android.version.sdkInt},
      );
    }
    final ios = await _plugin.iosInfo;
    return DeviceSnapshot(
      uid: ios.identifierForVendor ?? 'unknown-ios',
      platform: 'ios',
      info: {'name': ios.name, 'model': ios.model, 'system': ios.systemVersion},
    );
  }
}
