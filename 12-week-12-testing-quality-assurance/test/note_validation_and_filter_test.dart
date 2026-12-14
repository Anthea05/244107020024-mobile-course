import 'package:flutter_test/flutter_test.dart';
import 'package:week_5_local_storage_offline_first/data/local/note.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/filter_notes_by_title.dart';
import 'package:week_5_local_storage_offline_first/domain/usecases/validate_note_title.dart';

void main() {
  group('isValidNoteTitle', () {
    test('returns true for a valid note title', () {
      // Arrange
      const title = 'Catatan Kuliah Flutter';

      // Act
      final isValid = isValidNoteTitle(title);

      // Assert
      expect(isValid, isTrue);
    });

    test('returns false for an empty title', () {
      // Arrange
      const title = '';

      // Act
      final isValid = isValidNoteTitle(title);

      // Assert
      expect(isValid, isFalse);
    });

    test('returns false for a title containing only spaces', () {
      // Arrange
      const title = '   ';

      // Act
      final isValid = isValidNoteTitle(title);

      // Assert
      expect(isValid, isFalse);
    });

    test('returns true for a valid title with surrounding spaces', () {
      // Arrange
      const title = '  Judul Valid  ';

      // Act
      final isValid = isValidNoteTitle(title);

      // Assert
      expect(isValid, isTrue);
    });
  });

  group('filterNotesByTitle', () {
    final notes = [
      Note(title: 'Belajar Flutter'),
      Note(title: 'Catatan Dart'),
    ];

    test('returns all notes for an empty query', () {
      // Arrange
      const query = '';

      // Act
      final filteredNotes = filterNotesByTitle(notes, query);

      // Assert
      expect(filteredNotes, notes);
    });

    test('matches titles case-insensitively', () {
      // Arrange
      const query = 'flutter';

      // Act
      final filteredNotes = filterNotesByTitle(notes, query);

      // Assert
      expect(filteredNotes, [notes.first]);
    });

    test('returns an empty list when no title matches', () {
      // Arrange
      const query = 'liburan';

      // Act
      final filteredNotes = filterNotesByTitle(notes, query);

      // Assert
      expect(filteredNotes, isEmpty);
    });

    test('returns all notes for a query containing only spaces', () {
      // Arrange
      const query = '   ';

      // Act
      final filteredNotes = filterNotesByTitle(notes, query);

      // Assert
      expect(filteredNotes, notes);
    });
  });
}