import 'dart:async';
import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _method = MethodChannel('com.smartworldarafath.gboardpro/bridge');
  static const EventChannel _events = EventChannel('com.smartworldarafath.gboardpro/events');

  static Stream<Map<dynamic, dynamic>>? _eventStream;

  static Stream<Map<dynamic, dynamic>> get events {
    _eventStream ??= _events
        .receiveBroadcastStream()
        .where((e) => e is Map)
        .cast<Map<dynamic, dynamic>>()
        .handleError((_) {});
    return _eventStream!;
  }

  static Future<String?> loadStateJson() async {
    try {
      return await _method.invokeMethod<String>('loadStateJson');
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> saveStateJson(String json) async {
    try {
      return await _method.invokeMethod<bool>('saveStateJson', {'json': json}) ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> saveGeminiApiKey(String key) async {
    try {
      return await _method.invokeMethod<bool>('saveGeminiApiKey', {'key': key}) ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<String> loadGeminiApiKey() async {
    try {
      return await _method.invokeMethod<String>('loadGeminiApiKey') ?? '';
    } on MissingPluginException {
      return '';
    } catch (_) {
      return '';
    }
  }

  static Future<void> copyToClipboard(String text) async {
    try {
      await _method.invokeMethod('copyToClipboard', {'text': text});
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  static Future<void> openUrl(String url) async {
    try {
      await _method.invokeMethod('openUrl', {'url': url});
    } catch (_) {}
  }

  static Future<void> openAppSettings() async {
    try {
      await _method.invokeMethod('openAppSettings');
    } catch (_) {}
  }

  static Future<String?> getPendingDeepLink() async {
    try {
      return await _method.invokeMethod<String>('getPendingDeepLink');
    } catch (_) {
      return null;
    }
  }

  static Future<String> getDeviceSummary() async {
    try {
      return await _method.invokeMethod<String>('getDeviceSummary') ?? 'iPhone / iPad';
    } catch (_) {
      return 'iPhone / iPad';
    }
  }

  static Future<bool> checkKeyboardEnabled() async {
    try {
      return await _method.invokeMethod<bool>('checkKeyboardEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String> getNotificationStatus() async {
    try {
      return await _method.invokeMethod<String>('getNotificationStatus') ?? 'Not Authorized';
    } catch (_) {
      return 'Not Authorized';
    }
  }

  static Future<bool> requestNotificationPermission() async {
    try {
      return await _method.invokeMethod<bool>('requestNotificationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> startSpeechRecognition(String locale) async {
    try {
      await _method.invokeMethod('startSpeechRecognition', {'locale': locale});
    } catch (_) {}
  }

  static Future<void> stopSpeechRecognition() async {
    try {
      await _method.invokeMethod('stopSpeechRecognition');
    } catch (_) {}
  }
}
