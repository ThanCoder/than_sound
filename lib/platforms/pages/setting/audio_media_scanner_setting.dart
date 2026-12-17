import 'package:material_ui/material_ui.dart';
import 'package:than_sound/const_keys.dart';
import 'package:than_sound/core/utils/app_util.dart';
import 'package:than_sound/ui/index.dart';

class AudioMediaScannerSetting extends StatefulWidget {
  const new({super.key});

  @override
  State<AudioMediaScannerSetting> createState() =>
      _AudioMediaScannerSettingState();
}

class _AudioMediaScannerSettingState extends State<AudioMediaScannerSetting> {
  final cf = AppUtil.instance.config;
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: cf.stream.put.where(
        (e) => e.key == useAndroidAudioMediaScannerKey,
      ),
      builder: (context, asyncSnapshot) {
        return SwitchListTile.adaptive(
          tileColor: context.colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: .circular(15)),
          title: Text('Use Android Media Selector for Audio Files Scanner'),
          value: cf.getBool(
            useAndroidAudioMediaScannerKey,
            useAndroidAudioMediaScanner,
          ),
          onChanged: (value) {
            cf.putAndWriteAll(useAndroidAudioMediaScannerKey, value);
          },
        );
      },
    );
  }
}
