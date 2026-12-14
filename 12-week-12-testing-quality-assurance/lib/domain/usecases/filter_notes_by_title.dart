import '../../data/local/note.dart';

List<Note> filterNotesByTitle(List<Note> notes, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return notes;
  return notes
      .where((note) => note.title.toLowerCase().contains(normalizedQuery))
      .toList();
}
