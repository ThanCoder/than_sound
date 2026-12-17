import 'package:material_ui/material_ui.dart';
import 'package:than_sound/platforms/pages/now_playing/now_playing_home.dart';
import 'package:than_sound/ui/build_context_x.dart';

Future<void> goNowPlayingHome(BuildContext context) async {
  context.push(builder: (mainCtx) => NowPlayingHome());
}
