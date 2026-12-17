import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/earythm_colors.dart';
import '../../../core/theme/earythm_spacing.dart';
import '../../../core/theme/earythm_typography.dart';
import '../../../shared/widgets/earythm_scaffold.dart';
import '../../../shared/widgets/pill_chip.dart';
import '../../../shared/widgets/song_art.dart';
import '../../../shared/widgets/states/empty_state.dart';
import '../../player/presentation/mini_player.dart';
import '../domain/song.dart';
import '../providers/library_providers.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  static const _tabs = ['Songs', 'Albums', 'Artists', 'Playlists'];
  int _tab = 0;
  String _query = '';

  Future<void> _pickFolder() async {
    final dir = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose your music folder',
    );
    if (dir == null) return;
    await ref.read(libraryProvider.notifier).addFolder(dir);
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['mp3', 'flac', 'wav', 'm4a', 'aac', 'ogg', 'opus'],
      dialogTitle: 'Select audio files',
    );
    final paths = [
      for (final f in result?.files ?? const <PlatformFile>[])
        if (f.path != null) f.path!,
    ];
    await ref.read(libraryProvider.notifier).addFiles(paths);
  }

  Future<void> _rescan() => ref.read(libraryProvider.notifier).rescan();

  Future<void> _removeFolder(String folder) =>
      ref.read(libraryProvider.notifier).removeFolder(folder);

  List<Song> _visible(List<Song> songs) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return songs;
    return [
      for (final s in songs)
        if (s.title.toLowerCase().contains(q) ||
            (s.artist ?? '').toLowerCase().contains(q) ||
            (s.album ?? '').toLowerCase().contains(q))
          s,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);
    final progress = ref.watch(scanProgressProvider);
    final songs = _visible(library.songs);

    return EarythmScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: EarythmSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text('Your library', style: EarythmTypography.headline),
              ),
              IconButton(
                tooltip: 'Add audio files',
                onPressed: _pickFiles,
                icon: const Icon(Icons.library_add_outlined,
                    color: EarythmColors.textSecondary),
              ),
              IconButton(
                tooltip: 'Add music folder',
                onPressed: _pickFolder,
                icon: const Icon(Icons.create_new_folder_outlined,
                    color: EarythmColors.textSecondary),
              ),
              IconButton(
                tooltip: 'Rescan library',
                onPressed: library.scanning ? null : _rescan,
                icon: library.scanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh,
                        color: EarythmColors.textSecondary),
              ),
            ],
          ),
          if (library.folders.isNotEmpty) ...[
            const SizedBox(height: EarythmSpacing.sm),
            Wrap(
              spacing: EarythmSpacing.sm,
              runSpacing: EarythmSpacing.sm,
              children: [
                for (final f in library.folders)
                  InputChip(
                    label: Text(
                      f.split('/').last.isEmpty ? f : f.split('/').last,
                      style: EarythmTypography.label,
                    ),
                    deleteButtonTooltipMessage: 'Remove folder',
                    onDeleted: () => _removeFolder(f),
                    backgroundColor: EarythmColors.bgSurface,
                    side: const BorderSide(color: EarythmColors.borderStrong),
                  ),
              ],
            ),
          ],
          if (library.scanning) ...[
            const SizedBox(height: EarythmSpacing.sm),
            Text(
              'Indexing… ${progress ?? 0} files',
              style: EarythmTypography.label,
            ),
            const SizedBox(height: EarythmSpacing.xs),
            const LinearProgressIndicator(minHeight: 2),
          ] else if (library.lastMessage != null) ...[
            const SizedBox(height: EarythmSpacing.sm),
            Text(library.lastMessage!, style: EarythmTypography.label),
          ],
          const SizedBox(height: EarythmSpacing.md),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: EarythmTypography.body,
            decoration: InputDecoration(
              hintText: 'Search songs, artists, albums',
              hintStyle: EarythmTypography.bodySmall,
              prefixIcon: const Icon(Icons.search,
                  size: 20, color: EarythmColors.textMuted),
              filled: true,
              fillColor: EarythmColors.bgSurface,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: EarythmSpacing.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(EarythmRadius.pill),
                borderSide: const BorderSide(color: EarythmColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(EarythmRadius.pill),
                borderSide: const BorderSide(color: EarythmColors.border),
              ),
            ),
          ),
          const SizedBox(height: EarythmSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: EarythmSpacing.sm),
                    child: PillChip(
                      label: _tabs[i],
                      selected: i == _tab,
                      onTap: () => setState(() => _tab = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: EarythmSpacing.md),
          Expanded(
            child: songs.isEmpty
                ? EmptyState(
                    icon: Icons.folder_open_outlined,
                    title: _query.isEmpty
                        ? 'No ${_tabs[_tab].toLowerCase()} yet'
                        : 'No matches for "$_query"',
                    message: library.folders.isEmpty
                        ? 'Add a music folder and EARYTHM will index your '
                            'downloaded music.'
                        : 'Nothing found. Try rescanning the library.',
                    action: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FilledButton.icon(
                          onPressed: _pickFiles,
                          icon: const Icon(Icons.library_add_outlined),
                          label: const Text('Select audio files'),
                        ),
                        if (library.folders.isEmpty) ...[
                          const SizedBox(height: EarythmSpacing.sm),
                          TextButton.icon(
                            onPressed: _pickFolder,
                            icon: const Icon(Icons.create_new_folder_outlined),
                            label: const Text('Choose music folder'),
                          ),
                        ],
                      ],
                    ),
                  )
                : _SongList(songs: songs),
          ),
          const MiniPlayer(),
        ],
      ),
    );
  }
}

class _SongList extends ConsumerWidget {
  const _SongList({required this.songs});

  final List<Song> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: EarythmSpacing.lg),
      itemCount: songs.length,
      separatorBuilder: (context, i) =>
          const Divider(indent: 64, endIndent: EarythmSpacing.sm),
      itemBuilder: (context, i) {
        final song = songs[i];
        return ListTile(
          onTap: () => ref
              .read(playbackControllerProvider)
              .playQueue(songs, startIndex: i),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: EarythmSpacing.xs,
            vertical: EarythmSpacing.xs,
          ),
          leading: SongArt(artworkPath: song.artworkPath),
          title: Text(song.title,
              style: EarythmTypography.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          subtitle: Text(
            song.subtitle.isEmpty ? (song.format ?? 'Audio') : song.subtitle,
            style: EarythmTypography.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(song.durationLabel, style: EarythmTypography.mono),
        );
      },
    );
  }
}
