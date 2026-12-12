Peran: Senior Flutter Developer
Konteks: 
Aplikasi offline-first notes menggunakan Flutter dan SQLite (sqflite).
Struktur folder saat ini:

- lib/data/local/note.dart
- lib/data/repositories/note_repository.dart
- lib/presentation/pages/
- lib/presentation/widgets/

Berikut isi pubspec.yaml dan model Note saya:
[name: week_5_local_storage_offline_first
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at [https://developer.android.com/studio/publish/versioning](https://developer.android.com/studio/publish/versioning)
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# [https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html](https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html)
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.13.2

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.5.6
  flutter_riverpod: ^3.4.3
  sqflite: ^2.4.4+2
  path: ^1.9.1
  dio: ^5.11.1
  go_router: ^18.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0

# For information on the generic Dart part of this file, see the
# following page: [https://dart.dev/tools/pub/pubspec](https://dart.dev/tools/pub/pubspec)

# The following section is specific to Flutter packages.
flutter:

  # The following line ensures that the Material Icons font is
  # included with your application, so that you can use the icons in
  # the material Icons class.
  uses-material-design: true

  # To add assets to your application, add an assets section, like this:
  # assets:
  #   - images/a_dot_burr.jpeg
  #   - images/a_dot_ham.jpeg

  # An image asset can refer to one or more resolution-specific "variants", see
  # [https://flutter.dev/to/resolution-aware-images](https://flutter.dev/to/resolution-aware-images)

  # For details regarding adding assets from package dependencies, see
  # [https://flutter.dev/to/asset-from-package](https://flutter.dev/to/asset-from-package)

  # To add custom fonts to your application, add a fonts section here,
  # in this "flutter" section. Each entry in this list should have a
  # "family" key with the font family name, and a "fonts" key with a
  # list giving the asset and other descriptors for the font. For
  # example:
  # fonts:
  #   - family: Schyler
  #     fonts:
  #       - asset: fonts/Schyler-Regular.ttf
  #       - asset: fonts/Schyler-Italic.ttf
  #         style: italic
  #   - family: Trajan Pro
  #     fonts:
  #       - asset: fonts/TrajanPro.ttf
  #       - asset: fonts/TrajanPro_Bold.ttf
  #         weight: 700
  #
  # For details regarding fonts from package dependencies,
  # see [https://flutter.dev/to/font-from-package](https://flutter.dev/to/font-from-package)

class Note {
  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;

  Note({
    this.id,
    required this.title,
    this.body = '',
    DateTime? updatedAt,
    this.dirty = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: (map['title'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : DateTime.now(),
      // Mendukung int (SQLite 1/0) maupun bool bawaan Dart
      dirty: map['dirty'] == 1 || map['dirty'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'body': body,
      'updated_at': updatedAt.toIso8601String(),
      'dirty': dirty ? 1 : 0,
    };
  }
}]

Berikut potongan kode halaman daftar notes saya:
[child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // Info Waktu Terakhir Dibuka (SharedPreferences)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest..withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Terakhir dibuka: $_lastOpened',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  // Daftar Catatan
                  Card(
                    color: isDark ? Colors.grey.shade900 : Colors.amber.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daftar Catatan (Dirty: $_dirtyCount)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _addNote,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Tambah'),
                              ),
                            ],
                          ),
                          const Divider(),
                          if (_notes.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Text('Belum ada catatan lokal.'),
                            )
                          else
                            ..._notes.map(
                              (note) => NoteTile(
                                note: note,
                                onTap: () {
                                  if (note.id != null) {
                                    context.go('/note/${note.id}');
                                  }
                                },
                                onDelete: () async {
                                  if (note.id != null) {
                                    await globalNoteRepo.deleteNote(note.id!);
                                    await _loadNotes();
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),]

Tugas: 
Tambahkan fitur pencarian (search) judul notes secara real-time beserta tampilan empty state jika judul yang dicari tidak ditemukan.

Batas: 

- Jangan ubah skema tabel SQLite.
- Jangan panggil SQLite/NoteRepository langsung dari dalam widget untuk melakukan filter.
- Pisahkan logika filter ke fungsi/use case murni di folder lib/domain/usecases/ yang bebas dari import Flutter maupun sqflite.
- Maksimal 80 baris kode.

Output: 

1. Kode implementasi (use case filter + perubahan pada UI search bar & empty state).
2. 2 unit test untuk logika filter.
3. 1 widget test untuk empty state.