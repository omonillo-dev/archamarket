import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricProvider extends ChangeNotifier {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isEnabled = false;
  bool _isBiometricsAvailable = false;

  bool get isEnabled => _isEnabled;
  bool get isBiometricsAvailable => _isBiometricsAvailable;

  BiometricProvider() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool('biometric_enabled') ?? false;
    
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      _isBiometricsAvailable = canAuthenticate;
    } catch (e) {
      _isBiometricsAvailable = false;
    }
    notifyListeners();
  }

  Future<void> toggleBiometric(bool value) async {
    if (value) {
      // Try to authenticate before enabling to make sure it works
      bool authenticated = await authenticate();
      if (!authenticated) return;
    }
    
    _isEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', value);
    notifyListeners();
  }

  Future<bool> authenticate() async {
    try {
      return await auth.authenticate(
        localizedReason: 'Ilovaga kirish uchun barmoq izini tasdiqlang',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
