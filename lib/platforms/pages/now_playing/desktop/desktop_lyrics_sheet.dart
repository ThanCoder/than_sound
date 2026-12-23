import 'package:material_ui/material_ui.dart';
import 'package:than_sound/core/lyrics/ilyrics_controller.dart';
import 'package:than_sound/core/models/audio_file.dart';

class DesktopLyricsSheetProps {
  const new({
    required this.controller,
    required this.file,
    required this.pasteLyrics,
    required this.openLyricsFile,
    required this.searchOnline,
  });
  final LyricsController controller;
  final AudioFile file;
  final VoidCallback pasteLyrics;
  final VoidCallback openLyricsFile;
  final VoidCallback searchOnline;
}

class DesktopLyricsSheet extends StatefulWidget {
  const new({super.key, required this.props});
  final DesktopLyricsSheetProps props;

  @override
  State<DesktopLyricsSheet> createState() => _DesktopLyricsSheetState();

  static Future<void> show(
    BuildContext context, {
    required DesktopLyricsSheetProps props,
  }) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    // backgroundColor: col.surfaceContainerLow,
    builder: (context) => DesktopLyricsSheet(props: props),
  );
}

class _DesktopLyricsSheetState extends State<DesktopLyricsSheet> {
  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Lyrics',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: col.onSurface,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Choose how you want to add lyrics.',
            style: TextStyle(fontSize: 13, color: col.onSurfaceVariant),
          ),

          const SizedBox(height: 20),

          _lyricsOption(
            icon: Icons.edit_note_rounded,
            title: 'Paste Lyrics',
            subtitle: 'Write or paste lyrics manually',
            onTap: () {
              Navigator.pop(context);
              widget.props.pasteLyrics();
            },
          ),

          _lyricsOption(
            icon: Icons.folder_open_rounded,
            title: 'Open Lyrics File',
            subtitle: 'Import TXT or LRC file',
            onTap: null,
            //  () {
            //   Navigator.pop(context);
            //   widget.props.openLyricsFile();
            // },
          ),

          _lyricsOption(
            icon: Icons.language_rounded,
            title: 'Search Online',
            subtitle: 'Find lyrics using song title and artist',
            onTap: () {
              Navigator.pop(context);
              widget.props.searchOnline();
            },
          ),
        ],
      ),
    );
  }

  Widget _lyricsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: col.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: enabled
                        ? col.secondaryContainer
                        : col.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: enabled
                        ? col.onSecondaryContainer
                        : col.onSurfaceVariant,
                    size: 23,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: enabled ? col.onSurface : col.onSurfaceVariant,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: col.onSurfaceVariant.withValues(
                            alpha: enabled ? 1 : 0.5,
                          ),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: col.onSurfaceVariant.withValues(
                    alpha: enabled ? 1 : 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
