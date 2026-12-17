import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/song_art.dart';
import '../../library/providers/library_providers.dart';

/// Compact transport above the navigation bar. Hidden when nothing plays.
class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = ref.read(playbackControllerProvider).changes.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.read(playbackControllerProvider);
    final song = player.current;
    if (song == null) return const SizedBox.shrink();
    final duration = player.duration.inMilliseconds;
    final progress = duration == 0
        ? 0.0
        : (player.position.inMilliseconds / duration).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(top: EarythmSpacing.sm),
      child: Material(
        color: EarythmColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EarythmRadius.card),
          side: const BorderSide(color: EarythmColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: progress,
              minHeight: 2,
              backgroundColor: EarythmColors.bgElevated,
              color: EarythmColors.accentPurple,
            ),
            ListTile(
              dense: true,
              leading: SongArt(artworkPath: song.artworkPath, size: 36),
              title: Text(song.title,
                  style: EarythmTypography.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              subtitle: song.subtitle.isEmpty
                  ? null
                  : Text(song.subtitle,
                      style: EarythmTypography.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Previous',
                    onPressed: player.previous,
                    icon: const Icon(Icons.skip_previous, size: 22),
                  ),
                  IconButton(
                    tooltip: player.playing ? 'Pause' : 'Play',
                    onPressed: () async {
                      await player.togglePlayPause();
                    },
                    icon: Icon(
                      player.playing ? Icons.pause : Icons.play_arrow,
                      size: 26,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    onPressed: player.next,
                    icon: const Icon(Icons.skip_next, size: 22),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
