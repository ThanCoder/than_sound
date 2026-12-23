import 'package:than_sound/core/controllers/interfaces/i_controller.dart';
import 'package:than_sound/core/controllers/player_state/player_state_controller.dart';

class DesktopNowPlayingController extends IController {
  static final DesktopNowPlayingController instance =
      DesktopNowPlayingController._();
  DesktopNowPlayingController._();
  factory DesktopNowPlayingController() => instance;
  @override
  Future<void> init() async {}

  late final pCon = read<PlayerStateController>();

  PlayerStream get playerStream => pCon.stream;
  PlayerState get playerState => pCon.state;
  PlayerActions get playerActions => pCon.actions;
}
