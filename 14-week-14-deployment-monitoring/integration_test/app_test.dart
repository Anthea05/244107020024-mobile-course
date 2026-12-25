import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week_5_local_storage_offline_first/main.dart' as app;
import 'package:week_5_local_storage_offline_first/presentation/widgets/note_tile.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'alur utama: pengguna menambah catatan baru, mencari catatan, dan membuka detail',
    (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      final title = 'Catatan E2E ${DateTime.now().microsecondsSinceEpoch}';
      const body = 'Isi catatan yang dibuat melalui pengujian integrasi.';

      await tester.tap(find.byKey(const Key('add-note-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('note-title-field')), title);
      await tester.enterText(find.byKey(const Key('note-body-field')), body);
      await tester.tap(find.byKey(const Key('save-note-button')));
      await tester.pumpAndSettle();

      final noteTitleFinder = find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == title,
      );
      expect(noteTitleFinder, findsOneWidget);

      await tester.enterText(find.byKey(const Key('note-search-field')), title);
      await tester.pumpAndSettle();

      expect(find.byType(NoteTile), findsOneWidget);
      expect(noteTitleFinder, findsOneWidget);

      await tester.tap(noteTitleFinder);
      await tester.pumpAndSettle();

      expect(find.text('Detail Catatan'), findsOneWidget);
      expect(noteTitleFinder, findsOneWidget);
      expect(find.text(body), findsOneWidget);
    },
  );
}
