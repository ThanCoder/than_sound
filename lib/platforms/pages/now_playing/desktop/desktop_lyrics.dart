import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_sound/core/controllers/player_state/player_state_controller.dart';
import 'package:than_sound/core/lyrics/ilyrics_controller.dart';
import 'package:than_sound/core/models/audio_file.dart';
import 'package:than_sound/platforms/pages/now_playing/desktop/desktop_lyrics_sheet.dart';
import 'package:than_sound/ui/dialog/index.dart';
import 'package:url_launcher/url_launcher.dart';

class DesktopLyrics extends StatefulWidget {
  const new({
    super.key,
    required this.stream,
    required this.state,
    required this.file,
  });

  final PlayerStream stream;
  final PlayerState state;
  final AudioFile file;

  @override
  State<DesktopLyrics> createState() => _DesktopLyricsState();
}

class _DesktopLyricsState extends State<DesktopLyrics> {
  ColorScheme get col => Theme.of(context).colorScheme;
  final con = LyricsController.instance;
  StreamSubscription? _sub;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => con.load(widget.file));
    _sub = widget.stream.playlist.listen((_) {
      if (widget.state.current == null) return;
      con.load(widget.state.current!);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    con.clear();
    super.dispose();
  }

  void _showAddLyricsSheet() => DesktopLyricsSheet.show(
    context,
    props: .new(
      controller: con,
      file: widget.file,
      pasteLyrics: _pasteLyrics,
      openLyricsFile: _openLyricsFile,
      searchOnline: _searchOnline,
    ),
  );

  void _pasteLyrics() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;

    if (data != null && data.text != null) {
      final cf = await showPromptAlertDialog(
        context,
        props: .new(
          promptText: data.text!,
          maxLines: null,
          confirmText: 'Add Lyrics',
          title: 'Past Text',
        ),
      );
      if (cf == null) return;

      con.add(widget.file, .plain(data.text!));
    }
  }

  void _openLyricsFile() {
    // TODO: Open File Picker (.txt, .lrc)
  }

  Future<void> _searchOnline() async {
    final title = widget.file.autoTitle.trim();

    if (title.isEmpty) return;

    final query = '$title lyrics';

    final uri = Uri.https('www.google.com', '/search', {'q': query});

    await launchUrl(uri, mode: LaunchMode.externalApplication);

    // _pasteLyrics();
  }

  void _deleteLyrics() async {
    final cf = await showConfirmDialog(
      context,
      'Want to Delete?',
      confirmColor: col.onError,
      closeForegroundColor: col.error,
      confirmText: 'Remove Lyrics',
    );
    if (!cf) return;
    con.delete(widget.file);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: LyricsController.instance.loaded,
      initialData: LyricsController.instance.data,
      builder: (context, snapshot) {
        final data = snapshot.data;

        if (data == null || data.isEmpty) {
          return _emptyLyrics;
        }
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: col.onError,
                    foregroundColor: col.error,
                  ),
                  onPressed: _deleteLyrics,
                  icon: Icon(Icons.delete_forever_rounded),
                  label: Text('Delete'),
                ),
              ),
            ),

            if (data.type == .synchronized) _syncedLyrics(data.lines),
            if (data.type == .plainText) _plainLyrics(data.text!),
          ],
        );
        // return switch (data.type) {
        //   LyricsType.synchronized => _syncedLyrics(data.lines),
        //   LyricsType.plainText => _plainLyrics(data.text!),
        // };
      },
    );
  }

  Widget get _emptyLyrics {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lyrics_outlined, size: 48, color: col.onSurfaceVariant),

          const SizedBox(height: 16),

          Text(
            'No Lyrics Available',
            style: TextStyle(
              color: col.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Add lyrics to enjoy singing along.',
            style: TextStyle(color: col.onSurfaceVariant, fontSize: 13),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _showAddLyricsSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Lyrics'),
          ),

          const SizedBox(height: 8),

          TextButton.icon(
            onPressed: _searchOnline,
            icon: const Icon(Icons.language_rounded, size: 18),
            label: const Text('Search Online'),
          ),
        ],
      ),
    );
  }

  Widget _syncedLyrics(List<LyricLine> lyrics) {
    return StreamBuilder(
      stream: widget.stream.position,
      builder: (context, snapshot) {
        final index = findActiveLyric(lyrics, widget.state.position);

        return _syncedList(lyrics, index);
      },
    );
  }

  Widget _syncedList(List<LyricLine> lyrics, int activeIndex) {
    return SliverList.builder(
      itemCount: lyrics.length,
      itemBuilder: (context, index) {
        final active = index == activeIndex;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Text(
            lyrics[index].text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: active ? 20 : 16,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              color: active ? col.primary : col.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }

  Widget _plainLyrics(String text) {
    return SliverToBoxAdapter(
      // padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, height: 2, color: col.onSurface),
      ),
    );
  }
}
