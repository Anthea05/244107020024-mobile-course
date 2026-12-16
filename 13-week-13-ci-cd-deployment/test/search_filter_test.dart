import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/data/local/note.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/filter_notes_by_title.dart';

void main() {
  final notes = [Note(title: 'Belanja'), Note(title: 'Rapat Mingguan')];

  test('matches title case-insensitively and ignores surrounding spaces', () {
    expect(filterNotesByTitle(notes, '  bElAnJa  '), [notes.first]);
  });

  test('returns an empty list when no title matches the query', () {
    expect(filterNotesByTitle(notes, 'liburan'), isEmpty);
  });
}
