import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/data/local/note.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/filter_notes_by_title.dart';
import 'package:week_5_local_storage_offline_first/presentation/widgets/note_search_empty_state.dart';

void main() {
  testWidgets('shows empty state when title query has no match', (
    tester,
  ) async {
    final notes = [Note(title: 'Belanja')];
    var query = '';

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            final filteredNotes = filterNotesByTitle(notes, query);

            return Scaffold(
              body: Column(
                children: [
                  TextField(
                    key: const Key('note-search-field'),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  if (filteredNotes.isEmpty)
                    NoteSearchEmptyState(query: query),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('note-search-field')), 'rapat');
    await tester.pump();

    expect(
      find.text('Catatan dengan judul "rapat" tidak ditemukan.'),
      findsOneWidget,
    );
  });
}
