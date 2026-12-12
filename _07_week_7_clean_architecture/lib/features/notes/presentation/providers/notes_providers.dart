import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/note_repository_impl.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/get_notes.dart';
import '../../domain/entities/note.dart';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Tambahkan fungsi pembuka database ini
Future<Database> openNotesDb() async {
  return openDatabase(
    join(await getDatabasesPath(), 'notes_database.db'),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT, updated_at TEXT, dirty INTEGER)',
      );
    },
    version: 1,
  );
}

// Data layer: database opener disuntikkan (mudah diganti fake saat test)
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(openDb: openNotesDb);
});

// Domain layer: use case menerima abstraksi, bukan implementasi
final getNotesProvider = Provider<GetNotes>((ref) {
  return GetNotes(ref.watch(noteRepositoryProvider));
});

// Presentation layer: state untuk UI
final notesProvider = FutureProvider<List<Note>>((ref) async {
  final result = await ref.watch(getNotesProvider).call();
  if (result.failure != null) throw Exception(result.failure!.message);
  return result.notes;
});

final addNoteProvider =
    Provider<Future<String?> Function({required String title, String body})>((
      ref,
    ) {
      return ({required String title, String body = ''}) async {
        final result = await ref
            .read(noteRepositoryProvider)
            .addNote(title: title, body: body);
        if (result.failure != null) {
          return result.failure!.message;
        }
        ref.invalidate(notesProvider);
        return null;
      };
    });
