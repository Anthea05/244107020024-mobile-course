import 'package:flutter/material.dart';

class NoteSearchEmptyState extends StatelessWidget {
  const NoteSearchEmptyState({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      query.trim().isEmpty
          ? 'Belum ada catatan lokal.'
          : 'Catatan dengan judul "$query" tidak ditemukan.',
    ),
  );
}
