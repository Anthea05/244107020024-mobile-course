import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/core/monitoring/monitoring_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('redacts sensitive keys, email addresses, and credential-like values',
      () async {
    final output = <String>[];
    final previousDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => output.add(message ?? '');

    try {
      await MonitoringService().logEvent('privacy_check', {
        'email': 'person@example.com',
        'description': 'Contact person@example.com',
        'access_token': 'never-log-this-token',
        'count': 2,
      });
    } finally {
      debugPrint = previousDebugPrint;
    }

    final log = output.join('\n');
    expect(log, contains('[REDACTED]'));
    expect(log, contains('[REDACTED_EMAIL]'));
    expect(log, isNot(contains('person@example.com')));
    expect(log, isNot(contains('never-log-this-token')));
    expect(log, contains('count: 2'));
  });
}