import 'package:flutter/services.dart';

class WorkProfileChannel {
  static const MethodChannel _channel = MethodChannel('ruanggacha/work_profile');

  static void setStatusListener(
    void Function({
      required bool supported,
      required bool adminActive,
      required bool profileActive,
      required bool provisioningInProgress,
    }) onChange,
  ) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onStatusChanged') {
        final args = Map<String, dynamic>.from(call.arguments as Map? ?? {});
        onChange(
          supported: args['supported'] == true,
          adminActive: args['deviceAdminActive'] == true,
          profileActive: args['profileActive'] == true,
          provisioningInProgress: args['provisioningInProgress'] == true,
        );
      }
    });
  }

  static Future<Map<String, bool>> getWorkProfileStatus() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('getWorkProfileStatus');
      return {
        'supported': res?['supported'] == true,
        'deviceAdminActive': res?['deviceAdminActive'] == true,
        'profileActive': res?['profileActive'] == true,
        'provisioningInProgress': res?['provisioningInProgress'] == true,
      };
    } catch (_) {
      return {
        'supported': true,
        'deviceAdminActive': false,
        'profileActive': false,
        'provisioningInProgress': false,
      };
    }
  }

  static Future<bool> startWorkProfileSetup() async {
    try {
      return await _channel.invokeMethod<bool>('startWorkProfileSetup') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openFallbackSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openFallbackSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> installAppToWorkProfile({String packageName = '', String apkPath = ''}) async {
    try {
      return await _channel.invokeMethod<bool>('installAppToWorkProfile', {
            'packageName': packageName,
            'apkPath': apkPath,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> installBundleSession(String bundlePath) async {
    try {
      return await _channel.invokeMethod<bool>('installBundleSession', {'bundlePath': bundlePath}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> removeWorkProfile() async {
    try {
      return await _channel.invokeMethod<bool>('removeWorkProfile') ?? false;
    } catch (_) {
      return false;
    }
  }
}
