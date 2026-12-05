import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';

class AppLockService {
  static final _auth = LocalAuthentication();

  static bool get isEnabled =>
      Hive.box('prefs').get('app_lock', defaultValue: false) as bool;

  static Future<void> setEnabled(bool value) =>
      Hive.box('prefs').put('app_lock', value);

  static bool get isBiometricEnabled =>
      Hive.box('prefs').get('biometric_enabled', defaultValue: true) as bool;

  static Future<void> setBiometricEnabled(bool value) =>
      Hive.box('prefs').put('biometric_enabled', value);

  static Future<bool> authenticate(String reason) async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return true;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true, biometricOnly: false),
      );
    } on PlatformException {
      return true;
    }
  }
}
