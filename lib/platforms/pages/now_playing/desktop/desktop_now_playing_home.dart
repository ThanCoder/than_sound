import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';

import 'package:than_sound/core/controllers/player_state/player_state_controller.dart';
import 'package:than_sound/core/models/audio_file.dart';
import 'package:than_sound/platforms/pages/now_playing/desktop/desktop_lyrics.dart';
import 'package:than_sound/platforms/pages/now_playing/desktop/desktop_now_playing_controller.dart';
import 'package:than_sound/ui/build_context_x.dart';
import 'package:than_sound/platforms/components/audio_item_menu.dart';
import 'package:than_sound/platforms/components/audio_thumbnail.dart';
import 'package:than_sound/platforms/components/current_music_visualizer_widget.dart';
import 'package:than_sound/platforms/components/sound_volume_menu.dart';

enum NowPlayingTab { playlist, lyrics }

class DesktopNowPlayingHome extends StatefulWidget {
  const DesktopNowPlayingHome({super.key});

  @override
  State<DesktopNowPlayingHome> createState() => _DesktopNowPlayingHomeState();
}

class _DesktopNowPlayingHomeState extends State<DesktopNowPlayingHome> {
  final con = DesktopNowPlayingController.instance;

  ColorScheme get col => Theme.of(context).colorScheme;

  NowPlayingTab _currentTab = NowPlayingTab.playlist;

  void showItemMenu() => AudioItemMenu.show(
    context,
    file: con.playerState.current!,
    showContentAnimation: true,
  );

  void showVolumeMenu() => SoundVolumeMenu.show(context);

  void playSong(AudioFile file) async {
    // await con.playerActions.setCurrent(file);
    await con.playerActions.open(file);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: col.surface,
      body: SafeArea(
        child: Stack(
          fit: .expand,
          children: [
            Row(
              children: [
                Expanded(flex: 7, child: _playerSection()),

                const SizedBox(width: 10),

                Expanded(flex: 6, child: _playlistSection()),
              ],
            ),
            Positioned(
              left: 10,
              top: 10,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: col.surfaceContainer,
                  foregroundColor: col.onSurface,
                ),
                onPressed: () {
                  context.pop();
                },
                icon: Icon(Icons.arrow_back_ios_new_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playerSection() {
    return StreamBuilder(
      stream: con.playerStream.current,
      builder: (context, asyncSnapshot) {
        final current = con.playerState.current;
        return Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Cover
              if (current != null)
                SizedBox(
                  width: 200,
                  height: 200,
                  child: AudioThumbnail(file: current),
                ),

              Spacer(),

              Text(
                current?.autoTitle ?? 'Nothing Playing',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: col.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),

              Spacer(),

              Text(
                current?.meta.artist ?? 'Unknown Artist',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: col.onSurface, fontSize: 15),
              ),

              // const SizedBox(height: 28),
              Spacer(),

              _progress(),
              Spacer(),
              // const SizedBox(height: 20),
              _controls(),
            ],
          ),
        );
      },
    );
  }

  Widget _progress() {
    return StreamBuilder(
      stream: con.playerStream.position,
      builder: (context, asyncSnapshot) {
        final duration = con.playerState.duration.inMilliseconds;
        final position = con.playerState.position.inMilliseconds;

        return Column(
          children: [
            Slider(
              max: duration > 0 ? duration.toDouble() : 1,
              value: position.clamp(0, duration > 0 ? duration : 1).toDouble(),
              onChanged: duration <= 0
                  ? null
                  : (value) {
                      con.playerActions.seek(
                        Duration(milliseconds: value.toInt()),
                      );
                    },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  con.playerState.position.formatClockLabel(),
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                Text(
                  con.playerState.duration.formatClockLabel(),

                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _controls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          iconSize: 30,
          onPressed: con.playerActions.prev,
          icon: const Icon(Icons.skip_previous_rounded),
        ),

        const SizedBox(width: 20),

        FilledButton(
          onPressed: con.playerActions.playPause,
          style: FilledButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
          ),
          child: StreamBuilder(
            stream: con.playerStream.playing,
            builder: (context, asyncSnapshot) {
              return Icon(
                con.playerState.playing
                    ? Icons.pause_rounded
                    : Icons.play_arrow_outlined,
                size: 30,
              );
            },
          ),
        ),

        const SizedBox(width: 20),

        IconButton(
          iconSize: 30,
          onPressed: con.playerActions.next,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        SizedBox(width: 10),
        IconButton(
          onPressed: showVolumeMenu,
          icon: Icon(Icons.volume_up_outlined),
        ),
      ],
    );
  }

  Widget _playlistSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 32, right: 32, bottom: 24),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Now Playing',
                style: TextStyle(
                  color: col.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: showItemMenu,
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SegmentedButton<NowPlayingTab>(
            segments: const [
              ButtonSegment(
                value: NowPlayingTab.playlist,
                label: Text('Playlist'),
                icon: Icon(Icons.queue_music_rounded),
              ),
              ButtonSegment(
                value: NowPlayingTab.lyrics,
                label: Text('Lyrics'),
                icon: Icon(Icons.lyrics_outlined),
              ),
            ],
            selected: {_currentTab},
            onSelectionChanged: (value) {
              setState(() {
                _currentTab = value.first;
              });
            },
          ),

          const SizedBox(height: 16),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: switch (_currentTab) {
                NowPlayingTab.playlist => _playlistContent(),
                NowPlayingTab.lyrics => _lyricsContent(),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _playlistContent() {
    return CustomScrollView(
      key: const ValueKey('playlist'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'PLAYLIST',
              style: TextStyle(
                color: col.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        _listWidget(),
      ],
    );
  }

  Widget _listWidget() {
    return StreamBuilder(
      stream: con.playerStream.all.where(
        (e) => e is CurrentChanged || e is PlayOrderChanged,
      ),
      builder: (context, asyncSnapshot) {
        return SliverReorderableList(
          itemCount: con.playerState.playOrder.length,
          itemBuilder: (context, index) {
            final item = con.playerState.playOrder[index];
            return Row(
              key: ValueKey(item.id),
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Icon(Icons.drag_handle),
                ),
                SizedBox(width: 10),
                Expanded(child: _playlistItem(item, index)),
              ],
            );
          },
          onReorderItem: (oldIndex, newIndex) {
            final item = con.playerState.playOrder.removeAt(oldIndex);
            con.playerState.playOrder.insert(newIndex, item);
            setState(() {});
          },
        );
      },
    );
  }

  Widget _playlistItem(AudioFile file, int index) {
    final current = con.playerState.current;
    final selected = current != null && current.id == file.id;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => playSong(file),
        child: Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: .15)
                : col.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              if (selected)
                CurrentMusicVisualizerWidget()
              else
                SizedBox(
                  width: 30,
                  child: Text(
                    (index + 1).toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : col.onSurface,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (selected) SizedBox(width: 10),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: col.onSurface,
                ),
                child: AudioThumbnail(file: file),
                // const Icon(
                //   Icons.music_note_rounded,
                //   size: 18,
                //   color: Colors.white38,
                // ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  file.autoTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: col.onSurface, fontSize: 14),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                '03:54',
                style: TextStyle(color: col.onSurface, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lyricsContent() => DesktopLyrics(
    stream: con.playerStream,
    state: con.playerState,
    file: con.playerState.current!,
  );
}
