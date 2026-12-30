import 'package:flutter/services.dart';

const _channel = MethodChannel('lexivault/device');

/// Each call does nothing where the Android side is missing, such as in tests.
Future<T?> _call<T>(String method, [Object? argument]) async {
  try {
    return await _channel.invokeMethod<T>(method, argument);
  } on MissingPluginException {
    return null;
  }
}

Future<String?> takeShared() => _call<String>('takeShared');
Future<String?> listen() => _call<String>('listen');
Future<bool> speak(String text) async => await _call<bool>('speak', text) ?? false;

void onShared(void Function()? callback) => _channel.setMethodCallHandler(callback == null
    ? null
    : (call) async {
        if (call.method == 'shared') callback();
      });

/// Opens Android's "save to" screen. False if it was cancelled.
Future<bool> saveFile(String name, String text) async => await _call<bool>('save', {'name': name, 'text': text}) ?? false;

/// [time] is "HH:mm", or null to turn the daily reminder off.
Future<void> setReminder(String? time) => _call<void>('reminder', time);

/// Returns whether the weekly recap is now on.
Future<bool?> toggleRecap() => _call<bool>('recap');
