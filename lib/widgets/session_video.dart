import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class SessionVideo extends StatefulWidget {
  const SessionVideo({super.key, required this.path, this.allowDelete = true});
  final String path;
  final bool allowDelete;
  @override
  State<SessionVideo> createState() => _SessionVideoState();
}

class _SessionVideoState extends State<SessionVideo> {
  VideoPlayerController? _player;
  bool _deleted = false;
  String? _error;

  Future<void> _play() async {
    try {
      final player = VideoPlayerController.file(File(widget.path));
      await player.initialize();
      if (!mounted) { await player.dispose(); return; }
      setState(() => _player = player);
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _error = 'Video is unavailable or cannot be played.');
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Delete video?'), content: const Text('This removes the local recording.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))]));
    if (confirm != true) return;
    try {
      await _player?.dispose();
      _player = null;
      final directory = await getApplicationDocumentsDirectory();
      if (!widget.path.startsWith('${directory.path}${Platform.pathSeparator}journey_')) throw StateError('Unexpected video path');
      final file = File(widget.path);
      if (await file.exists()) await file.delete();
      if (mounted) setState(() => _deleted = true);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not delete the video.');
    }
  }

  @override
  void dispose() { _player?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Journey video', style: TextStyle(fontWeight: FontWeight.bold)),
    if (_deleted) const Text('Video deleted') else ...[
      if (_player != null) AspectRatio(aspectRatio: _player!.value.aspectRatio, child: VideoPlayer(_player!)),
      if (_error != null) Text(_error!),
      Wrap(children: [TextButton(onPressed: _player == null ? _play : () { setState(() { if (_player!.value.isPlaying) { _player!.pause(); } else { _player!.play(); } }); }, child: Text(_player == null ? 'Play video' : (_player!.value.isPlaying ? 'Pause' : 'Play'))), if (widget.allowDelete) TextButton(onPressed: _delete, child: const Text('Delete video'))]),
    ],
  ]);
}
