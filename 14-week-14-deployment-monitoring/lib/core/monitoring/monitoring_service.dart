import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class MonitoringService {
  static final RegExp _sensitiveKey = RegExp(
    r'(email|password|passwd|api[_-]?key|token|authorization|phone|address|full[_-]?name|user[_-]?id|username)',
    caseSensitive: false,
  );
  static final RegExp _email = RegExp(
    r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
    caseSensitive: false,
  );
  static final RegExp _credential = RegExp(
    r'\b(Bearer\s+)?[A-Za-z0-9_\-]{24,}\b',
    caseSensitive: false,
  );

  Future<void> logEvent(String name, [Map<String, Object?>? params]) async {
    final sanitizedParams = _sanitizeMap(params ?? {});
    debugPrint('[analytics] $name $sanitizedParams');

    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: _analyticsParams(sanitizedParams),
      );
    } catch (error) {
      debugPrint('[analytics] Firebase delivery unavailable: ${_sanitize(error.toString())}');
    }
  }

  Future<void> recordError(
    Object error,
    StackTrace stack, {
    String? reason,
  }) async {
    final sanitizedError = _sanitize(error.toString());
    final sanitizedStack = _sanitize(stack.toString());
    final sanitizedReason = reason == null ? null : _sanitize(reason);
    debugPrint('[error] ${sanitizedReason ?? 'non-fatal'}: $sanitizedError\n$sanitizedStack');

    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseCrashlytics.instance.recordError(
        sanitizedError,
        StackTrace.fromString(sanitizedStack),
        reason: sanitizedReason,
        fatal: false,
      );
    } catch (deliveryError) {
      debugPrint('[crashlytics] Firebase delivery unavailable: ${_sanitize(deliveryError.toString())}');
    }
  }

  Map<String, Object?> _sanitizeMap(Map<String, Object?> values) {
    return values.map((key, value) {
      if (_sensitiveKey.hasMatch(key)) return MapEntry(key, '[REDACTED]');
      return MapEntry(key, _sanitizeValue(value));
    });
  }

  Object? _sanitizeValue(Object? value) {
    if (value is String) return _sanitize(value);
    if (value is Map<String, Object?>) return _sanitizeMap(value);
    if (value is List) return value.map(_sanitizeValue).toList();
    return value;
  }

  Map<String, Object> _analyticsParams(Map<String, Object?> params) {
    return params.map((key, value) => MapEntry(key, value)).where((entry) {
      return entry.value is String || entry.value is num;
    }).fold(<String, Object>{}, (result, entry) {
      result[entry.key] = entry.value as Object;
      return result;
    });
  }

  String _sanitize(String value) {
    return value
        .replaceAll(_email, '[REDACTED_EMAIL]')
        .replaceAll(_credential, '[REDACTED_SECRET]');
  }
}