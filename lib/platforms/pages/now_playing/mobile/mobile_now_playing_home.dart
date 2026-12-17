import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';

import 'package:than_sound/core/controllers/interfaces/i_controller.dart';
import 'package:than_sound/core/controllers/player_state/player_state_controller.dart';
import 'package:than_sound/ui/build_context_x.dart';
import 'package:than_sound/platforms/components/sleep_timer/sleep_timer_page.dart';
import 'package:than_sound/platforms/components/sound_volume_menu.dart';
import 'package:than_sound/platforms/components/audio_item_menu.dart';
import 'package:than_sound/platforms/components/player_playlist_menu.dart';
import 'package:than_sound/platforms/pages/now_playing/player_theme/interfaces/player_ui_context.dart';
import 'package:than_sound/platforms/pages/now_playing/mobile/now_playing_themes/mobile_default_player_content_theme.dart';
import 'package:than_sound/platforms/pages/now_playing/player_theme/ui_context_creator.dart';
import 'package:than_sound/platforms/pages/now_playing/mobile/mobile_player_ui_actions.dart';

class MobileNowPlayingHome extends StatefulWidget {
  const MobileNowPlayingHome({super.key});

  @override
  State<MobileNowPlayingHome> createState() => _MobileNowPlayingHomeState();
}

class _MobileNowPlayingHomeState extends State<MobileNowPlayingHome> {
  @override
  void initState() {
    init();
    super.initState();
  }

  final PlayerStateController pc =
      ControllerManager.read<PlayerStateController>();
  late PlayerUiContext ctx;
  void init() {
    ctx = UiContextCreator.create(
      uiActions: MobilePlayerUiActions(
        playPause: pc.actions.playPause,
        next: pc.actions.next,
        previous: pc.actions.prev,
        seek: pc.actions.seek,
        playlist: showPlayList,
        sleepTimer: goSleepTimerPage,
        more: showItemMenu,
        volume: showVolumeMenu,
      ),
    );
  }

  final currentTheme = MobileDefaultPlayerContentTheme();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: !TPlatform.isDesktop ? null : AppBar(),
      body: StreamBuilder(
        stream: pc.stream.current,
        builder: (context, snapshot) {
          return currentTheme.build(context, ctx);
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Playlist
  // ---------------------------------------------------------------------------

  void showPlayList() => PlayerPlaylistMenu.show(context);

  void showItemMenu() => AudioItemMenu.show(
    context,
    file: pc.state.current!,
    showContentAnimation: true,
  );

  void showVolumeMenu() => SoundVolumeMenu.show(context);

  void goSleepTimerPage() {
    context.pushMaterialPageRoute(builder: (mainCtx) => SleepTimerPage());
  }
}
