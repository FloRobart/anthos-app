import 'dart:io';

import 'package:anthos_app/data/services/scan/android_library_scanner.dart';
import 'package:anthos_app/data/services/scan/desktop_library_scanner.dart';
import 'package:anthos_app/data/services/scan/library_scanner.dart';
import 'package:path/path.dart' as path;

/// The scanner of the platform: the MediaStore on Android, the folders of the user on a computer.
LibraryScanner createLibraryScanner({
  required Future<List<String>> Function() readMusicFolders,
}) {
  if (Platform.isAndroid) return AndroidLibraryScanner();

  return DesktopLibraryScanner(readMusicFolders: readMusicFolders);
}

/// The music folder of the user on a computer: the one of its desktop (XDG on Linux, in its
/// language), or "Music" in its personal folder. Null when there is none.
Future<String?> findDefaultMusicFolder() async {
  final homeFolder =
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  if (homeFolder == null) return null;

  final candidates = [
    ?await _readXdgMusicFolder(homeFolder),
    path.join(homeFolder, 'Music'),
    path.join(homeFolder, 'Musique'),
  ];

  for (final candidate in candidates) {
    if (await Directory(candidate).exists()) return candidate;
  }

  return null;
}

/// The music folder written in ~/.config/user-dirs.dirs by the Linux desktops, translated in the
/// language of the user ("Musique" in French).
Future<String?> _readXdgMusicFolder(String homeFolder) async {
  final settingsFile = File(path.join(homeFolder, '.config', 'user-dirs.dirs'));
  if (!await settingsFile.exists()) return null;

  final musicLine = RegExp(r'^XDG_MUSIC_DIR="(.+)"$', multiLine: true);
  final match = musicLine.firstMatch(await settingsFile.readAsString());
  final folder = match?.group(1)?.replaceFirst(r'$HOME', homeFolder);

  return folder;
}
