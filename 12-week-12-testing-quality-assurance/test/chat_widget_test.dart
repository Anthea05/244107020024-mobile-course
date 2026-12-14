import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/ai/ai_service.dart';
import 'package:week_5_local_storage_offline_first/features/chat_screen.dart';

class FakeAiService extends AiService {
  @override
  Future<Stream<String>> askStream(String question) async {
    throw Exception('HTTP 429');
  }
}

void main() {
  testWidgets('shows the busy service fallback when sending a message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ChatScreen(aiService: FakeAiService())),
    );

    await tester.enterText(
      find.byType(TextField),
      'Tolong ringkas catatan ini',
    );
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Layanan AI Sibuk'), findsOneWidget);
  });
}
