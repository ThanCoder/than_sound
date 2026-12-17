import 'package:flutter/widgets.dart';
import 'package:than_sound/const_keys.dart';
import 'package:than_sound/platforms/pages/now_playing/desktop/desktop_now_playing_home.dart';
import 'package:than_sound/platforms/pages/now_playing/mobile/mobile_now_playing_home.dart';

class NowPlayingHome extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= appUseUiDesktopMinWidth) {
          return DesktopNowPlayingHome();
        }
        return const MobileNowPlayingHome();
      },
    );
  }
}
