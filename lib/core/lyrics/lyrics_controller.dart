part of 'ilyrics_controller.dart';

class LyricsController extends ILyricsController {
  static final LyricsController instance = LyricsController._();

  LyricsController._();

  factory LyricsController() => instance;

  final _event = StreamController<LyricsData>.broadcast();

  LyricsData _data = const LyricsData(type: LyricsType.plainText);

  @override
  LyricsData get data => _data;

  @override
  Stream<LyricsData> get loaded => _event.stream;

  @override
  Future<void> clear() async {
    _data = const LyricsData(type: LyricsType.plainText);

    _event.add(_data);
  }

  Directory get lyricsFolder {
    final cf = AppUtil.instance.getPlatformConfigPath();
    final dir = Directory(cf);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  File _getLyricsFile(AudioFile file, LyricsType type) {
    final p = lyricsFolder.join('lyrics-${file.id}.${type.extension}');
    return File(p);
  }

  @override
  Future<void> load(AudioFile file) async {
    final lf = _getLyricsFile(file, data.type);
    // Mock LRC
    // _data = LyricsData.synced(MockLyrics.data);

    // Plain text စမ်းချင်ရင်
    // _data = LyricsData.plain(MockLyrics.plainText);
    if (lf.existsSync()) {
      _data = .plain(await lf.readAsString());
    } else {
      _data = LyricsData.plain('');
    }

    _event.add(_data);
  }

  @override
  Future<void> add(AudioFile file, LyricsData data) async {
    final lf = _getLyricsFile(file, data.type);
    if (data.text != null) {
      await lf.writeAsString(data.text!);
    }
    _data = data;
    _event.add(_data);
  }

  @override
  Future<void> delete(AudioFile file) async {
    final lf = _getLyricsFile(file, data.type);

    if (lf.existsSync()) {
      await lf.deleteSafe();
      _data = LyricsData.plain('');
      _event.add(_data);
    }
  }
}

class MockLyrics {
  static final List<LyricLine> data = [
    LyricLine(time: Duration(seconds: 0), text: 'When the night has come'),
    LyricLine(time: Duration(seconds: 5), text: 'And the land is dark'),
    LyricLine(
      time: Duration(seconds: 10),
      text: 'And the moon is the only light we see',
    ),
    LyricLine(time: Duration(seconds: 16), text: 'No, I won’t be afraid'),
    LyricLine(time: Duration(seconds: 21), text: 'No, I won’t be afraid'),
    LyricLine(time: Duration(seconds: 27), text: 'Just as long as you stand'),
    LyricLine(time: Duration(seconds: 32), text: 'Stand by me'),
    LyricLine(time: Duration(seconds: 38), text: 'So darling, darling'),
    LyricLine(time: Duration(seconds: 43), text: 'Stand by me'),
    LyricLine(time: Duration(seconds: 48), text: 'Oh, stand by me'),
    LyricLine(time: Duration(seconds: 54), text: 'Stand by me, stand by me'),
    LyricLine(time: Duration(seconds: 60), text: 'Whenever you’re in trouble'),
    LyricLine(time: Duration(seconds: 66), text: 'Won’t you stand by me?'),
    LyricLine(time: Duration(seconds: 72), text: 'Oh, stand by me'),
  ];
}
