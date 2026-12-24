import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';

class DeviceInfoSnapshot {
  const DeviceInfoSnapshot({
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.sdkInt,
  });

  final String manufacturer;
  final String brand;
  final String model;
  final int sdkInt;

  String get normalizedBrand {
    final m = manufacturer.toLowerCase();
    final b = brand.toLowerCase();
    if (m.contains('tecno') || b.contains('tecno')) return 'tecno';
    if (m.contains('infinix') || b.contains('infinix')) return 'infinix';
    if (m.contains('itel') || b.contains('itel')) return 'itel';
    if (m.contains('xiaomi') ||
        m.contains('redmi') ||
        m.contains('poco') ||
        b.contains('xiaomi') ||
        b.contains('redmi') ||
        b.contains('poco')) {
      return 'xiaomi';
    }
    if (m.contains('samsung') || b.contains('samsung')) return 'samsung';
    if (m.contains('oppo') || m.contains('realme') || b.contains('oppo')) {
      return 'oppo';
    }
    if (m.contains('huawei') || m.contains('honor')) return 'huawei';
    return 'android';
  }
}

class DeviceChannel {
  static const MethodChannel _channel = MethodChannel(
    'bf.santefaso.app/device',
  );

  Future<DeviceInfoSnapshot> getDeviceInfo() async {
    if (!Platform.isAndroid) {
      return const DeviceInfoSnapshot(
        manufacturer: 'other',
        brand: 'other',
        model: '',
        sdkInt: 0,
      );
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getDeviceInfo',
      );
      return DeviceInfoSnapshot(
        manufacturer: (raw?['manufacturer'] as String?) ?? '',
        brand: (raw?['brand'] as String?) ?? '',
        model: (raw?['model'] as String?) ?? '',
        sdkInt: (raw?['sdkInt'] as int?) ?? 0,
      );
    } catch (e) {
      SafeLogger.warn('device', 'get_device_info_failed');
      return const DeviceInfoSnapshot(
        manufacturer: '',
        brand: '',
        model: '',
        sdkInt: 0,
      );
    }
  }

  /// Luminosité maximale tant que l'app est affichée, sinon réglage du téléphone.
  Future<void> setMaxBrightness(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setMaxBrightness', enabled);
    } catch (e) {
      SafeLogger.warn('device', 'set_max_brightness_failed');
    }
  }

  Future<bool> openBatterySettings() async {
    if (!Platform.isAndroid) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('openBatterySettings');
      return ok ?? false;
    } catch (e) {
      SafeLogger.warn('device', 'open_battery_settings_failed');
      return false;
    }
  }

  Future<bool> openAppSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('openAppSettings');
      return ok ?? false;
    } catch (e) {
      SafeLogger.warn('device', 'open_app_settings_failed');
      return false;
    }
  }
}
