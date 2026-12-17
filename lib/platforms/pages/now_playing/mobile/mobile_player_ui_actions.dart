import 'package:material_ui/material_ui.dart';
import 'package:than_sound/platforms/pages/now_playing/player_theme/interfaces/player_ui_actions.dart';

class MobilePlayerUiActions extends PlayerUiActions {
  MobilePlayerUiActions({
    required super.playPause,
    required super.next,
    required super.previous,
    required super.seek,
    required this.playlist,
    required this.sleepTimer,
    required this.more,
    required this.volume,
  });

  final VoidCallback playlist;
  final VoidCallback sleepTimer;
  final VoidCallback more;
  final VoidCallback volume;
}
