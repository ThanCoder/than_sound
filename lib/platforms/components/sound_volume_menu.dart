import 'package:material_ui/material_ui.dart';

import 'package:than_sound/core/controllers/interfaces/i_controller.dart';
import 'package:than_sound/core/controllers/player_state/player_state_controller.dart';
import 'package:than_sound/ui/build_context_x.dart';

class SoundVolumeMenu extends StatefulWidget {
  const SoundVolumeMenu({super.key});

  @override
  State<SoundVolumeMenu> createState() => _SoundVolumeMenuState();

  static Future<void> show(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SoundVolumeMenu(),
    );
  }
}

class _SoundVolumeMenuState extends State<SoundVolumeMenu> {
  final py = ControllerManager.read<PlayerStateController>().player;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        spacing: 10,
        children: [
          StreamBuilder(
            stream: py.stream.volume,
            builder: (context, asyncSnapshot) {
              return _VolumeWidget(
                value: py.state.settings.volume,
                max: 150,
                onChanged: py.setVolume,
                icon: Icon(Icons.volume_up_rounded),
                title: 'Player',
              );
            },
          ),
          SizedBox(height: 25),
        ],
      ),
    );
  }
}

class _VolumeWidget extends StatelessWidget {
  const _VolumeWidget({
    required this.value,
    required this.max,
    this.onChanged,
    required this.title,
    required this.icon,
  }) : min = 0.0;

  final double value;
  final double min;
  final double max;
  final String title;
  final Widget icon;
  final void Function(double value)? onChanged;

  @override
  Widget build(BuildContext context) {
    final col = context.colorScheme;
    return Container(
      padding: .symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: col.surfaceContainer,
        borderRadius: .circular(15),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            spacing: 5,
            children: [
              Text(title, style: TextStyle(fontSize: 17, fontWeight: .w600)),
            ],
          ),

          SizedBox(height: 5),
          Slider(
            min: min,
            max: max,
            value: value.clamp(min, max),
            onChanged: onChanged,
          ),
          SizedBox(height: 2),
          Padding(
            padding: .symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text('${min.toInt()}%'),
                Text('${value.toStringAsFixed(0)}%'),
                Text('${max.toInt()}%'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
