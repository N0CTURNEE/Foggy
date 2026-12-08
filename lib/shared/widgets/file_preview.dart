import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utilities/formatters.dart';

enum PreviewKind { image, video, audio, other }

PreviewKind kindOfPath(String path) {
  final dot = path.lastIndexOf('.');
  final ext = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  const img = {'jpg', 'jpeg', 'png', 'webp', 'gif', 'bmp', 'heic', 'heif'};
  const vid = {'mp4', 'mov', 'mkv', 'avi', 'webm', '3gp', 'm4v'};
  const aud = {'mp3', 'm4a', 'wav', 'ogg', 'flac', 'aac', 'opus', 'wma'};
  if (img.contains(ext)) return PreviewKind.image;
  if (vid.contains(ext)) return PreviewKind.video;
  if (aud.contains(ext)) return PreviewKind.audio;
  return PreviewKind.other;
}

IconData iconForKind(PreviewKind k) => switch (k) {
      PreviewKind.image => Icons.image_rounded,
      PreviewKind.video => Icons.videocam_rounded,
      PreviewKind.audio => Icons.music_note_rounded,
      PreviewKind.other => Icons.insert_drive_file_rounded,
    };

                                                                                 
class FilePreview extends StatelessWidget {
  final String path;
  const FilePreview({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    final name = path.split('/').last;
    switch (kindOfPath(path)) {
      case PreviewKind.image:
        return GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => Dialog.fullscreen(
              backgroundColor: Colors.black,
              child: Stack(children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: Center(
                        child: Image.file(File(path),
                            cacheWidth: 2048, filterQuality: FilterQuality.medium)),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: Image.file(File(path),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  cacheWidth: 1200,
                  errorBuilder: (_, __, ___) => _card(name, PreviewKind.image)),
            ),
          ),
        );
      case PreviewKind.video:
      case PreviewKind.audio:
        return _MediaPlayer(path: path, isAudio: kindOfPath(path) == PreviewKind.audio);
      case PreviewKind.other:
        return _card(name, PreviewKind.other);
    }
  }

  Widget _card(String name, PreviewKind k) {
    int size = 0;
    try {
      size = File(path).lengthSync();
    } catch (_) {}
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SX.bg.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SX.stroke),
      ),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: SX.decodeGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(iconForKind(k), color: SX.bg),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(Formatters.fileSize(size),
                style: const TextStyle(color: SX.muted, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
  }
}

class _MediaPlayer extends StatefulWidget {
  final String path;
  final bool isAudio;
  const _MediaPlayer({required this.path, required this.isAudio});
  @override
  State<_MediaPlayer> createState() => _MediaPlayerState();
}

class _MediaPlayerState extends State<_MediaPlayer> {
  late final VideoPlayerController _c = VideoPlayerController.file(File(widget.path));
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c.initialize().then((_) {
      if (mounted) setState(() => _ready = true);
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
    _c.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: SX.bg.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: SX.stroke)),
        child: const Text(
            'Can\'t play this format inside the app. Save it and play it with another app.',
            style: TextStyle(color: SX.muted)),
      );
    }
    if (!_ready) {
      return const SizedBox(
          height: 160, child: Center(child: CircularProgressIndicator()));
    }
    final v = _c.value;
    final total = v.duration.inMilliseconds.clamp(1, 1 << 31);
    final pos = v.position.inMilliseconds.clamp(0, total);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        color: Colors.black,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (widget.isAudio)
            Container(
              height: 150,
              width: double.infinity,
              decoration: const BoxDecoration(gradient: SX.decodeGradient),
              child: const Icon(Icons.music_note_rounded, size: 72, color: SX.bg),
            )
          else
            AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(_c)),
          Container(
            color: SX.surface2,
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            child: Row(children: [
              IconButton(
                icon: Icon(v.isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded),
                iconSize: 38,
                color: SX.mint,
                onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
              ),
              Expanded(
                child: Slider(
                  value: pos.toDouble(),
                  max: total.toDouble(),
                  activeColor: SX.mint,
                  inactiveColor: SX.stroke,
                  onChanged: (x) => _c.seekTo(Duration(milliseconds: x.round())),
                ),
              ),
              Text('${_fmt(v.position)} / ${_fmt(v.duration)}',
                  style: const TextStyle(fontSize: 11.5, color: SX.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
