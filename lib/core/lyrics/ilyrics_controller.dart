import 'dart:async';
import 'dart:io';

import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:than_pkg_linux/core/utils/path_ext.dart';
import 'package:than_sound/core/models/audio_file.dart';
import 'package:than_sound/core/utils/app_util.dart';

part 'lyrics_controller.dart';

abstract interface class ILyricsController {
  Stream<LyricsData> get loaded;
  LyricsData get data;

  Future<void> load(AudioFile file);
  Future<void> delete(AudioFile file);

  Future<void> clear();

  Future<void> add(AudioFile file, LyricsData data);
}

class LyricLine {
  const LyricLine({required this.time, required this.text});

  final Duration time;
  final String text;
}

enum LyricsType {
  synchronized,
  plainText;

  String get extension => switch (this) {
    LyricsType.synchronized => 'lrc',
    LyricsType.plainText => 'txt',
  };
}

class LyricsData {
  const LyricsData({required this.type, this.lines = const [], this.text});

  final LyricsType type;

  // LRC
  final List<LyricLine> lines;

  // Plain text
  final String? text;

  bool get isEmpty => lines.isEmpty && (text == null || text!.trim().isEmpty);

  factory LyricsData.synced(List<LyricLine> lines) {
    return LyricsData(type: LyricsType.synchronized, lines: lines);
  }

  factory LyricsData.plain(String text) {
    return LyricsData(type: LyricsType.plainText, text: text);
  }
}

int findActiveLyric(List<LyricLine> lyrics, Duration position) {
  var low = 0;
  var high = lyrics.length - 1;
  var result = -1;

  while (low <= high) {
    final mid = (low + high) ~/ 2;

    if (lyrics[mid].time <= position) {
      result = mid;
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }

  return result;
}
