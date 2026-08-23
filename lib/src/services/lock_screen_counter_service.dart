import 'package:flutter/services.dart';

class LockScreenCounterService {
  const LockScreenCounterService();

  static const _channel = MethodChannel(
    'com.ibrahimzengin.zikirmatik/lock_counter',
  );

  Future<bool> isActive() async =>
      await _channel.invokeMethod<bool>('isActive') ?? false;

  Future<bool> activate() async =>
      await _channel.invokeMethod<bool>('activate') ?? false;

  Future<void> deactivate() => _channel.invokeMethod<void>('deactivate');

  Future<void> refresh() => _channel.invokeMethod<void>('refresh');
}
