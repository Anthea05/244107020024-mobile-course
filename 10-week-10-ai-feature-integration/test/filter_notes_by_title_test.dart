import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/data/local/note.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/filter_notes_by_title.dart';

void main() {
  final notes = [Note(title: 'Belanja'), Note(title: 'Rapat Mingguan')];

  test('matches title case-insensitively and ignores surrounding spaces', () {
    expect(filterNotesByTitle(notes, '  BELANJA '), [notes.first]);
  });

  test('returns all notes for an empty query and none for no match', () {
    expect(filterNotesByTitle(notes, '  '), notes);
    expect(filterNotesByTitle(notes, 'liburan'), isEmpty);
  });
}
