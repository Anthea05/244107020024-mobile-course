import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_clean_architecture/core/errors/failures.dart';
import 'package:week7_clean_architecture/features/notes/domain/entities/note.dart';
import 'package:week7_clean_architecture/features/notes/domain/repositories/note_repository.dart';
import 'package:week7_clean_architecture/features/notes/presentation/providers/notes_providers.dart';
import 'package:week7_clean_architecture/main.dart';

class _FakeNoteRepository implements NoteRepository {
  _FakeNoteRepository({List<Note>? items, this.fail = false, this.completer})
    : items = List<Note>.from(items ?? const []);

  final List<Note> items;
  final bool fail;
  final Completer<List<Note>>? completer;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (completer != null) {
      final notes = await completer!.future;
      return (notes: notes, failure: null);
    }
    if (fail) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('db error'),
      );
    }
    return (notes: List<Note>.unmodifiable(items), failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    final note = Note(
      id: items.length + 1,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 12, 11),
    );
    items.add(note);
    return (note: note, failure: null);
  }
}

void main() {
  testWidgets('MyApp menampilkan CircularProgressIndicator saat loading', (
    tester,
  ) async {
    final completer = Completer<List<Note>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            _FakeNoteRepository(completer: completer),
          ),
        ],
        child: const MyApp(),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets('MyApp menampilkan pesan kosong saat notes kosong', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(_FakeNoteRepository()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catatan'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('MyApp menampilkan daftar notes dari repository', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            _FakeNoteRepository(
              items: [
                Note(
                  id: 1,
                  title: 'Judul 1',
                  body: 'Isi 1',
                  updatedAt: DateTime(2026, 12, 10),
                ),
              ],
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Judul 1'), findsOneWidget);
    expect(find.text('Isi 1'), findsOneWidget);
  });

  testWidgets('MyApp menampilkan pesan error saat repository gagal', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            _FakeNoteRepository(fail: true),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Terjadi kesalahan:'), findsOneWidget);
  });

  testWidgets('FAB membuka dialog tambah catatan dengan validasi judul kosong', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(_FakeNoteRepository()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Catatan'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Judul tidak boleh kosong'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul'),
      'Catatan Baru',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Isi Catatan'),
      'Isi baru',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Catatan'), findsNothing);
    expect(find.text('Catatan Baru'), findsOneWidget);
    expect(find.text('Isi baru'), findsOneWidget);
  });
}
