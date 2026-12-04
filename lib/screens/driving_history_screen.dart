import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/driving_session.dart';
import '../services/session_storage.dart';
import '../widgets/app_widgets.dart';
import '../widgets/session_card.dart';

class DrivingHistoryScreen extends StatefulWidget {
  const DrivingHistoryScreen({super.key});
  @override
  State<DrivingHistoryScreen> createState() => _DrivingHistoryScreenState();
}

class _DrivingHistoryScreenState extends State<DrivingHistoryScreen> {
  late Future<List<DrivingSession>> _sessions;

  @override
  void initState() {
    super.initState();
    _sessions = SessionStorage().loadSessions();
  }

  Future<void> _share(DrivingSession session) async {
    final date = session.startedAt;
    final text = 'Driving session · ${date.day}/${date.month}/${date.year}\n'
        'Duration: ${session.duration.inMinutes} min ${session.duration.inSeconds.remainder(60)} sec\n'
        'Experimental turns detected: ${session.turningEvents}\n'
        'Acceleration and braking detection unavailable.';
    try {
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open sharing. Please try again.')));
    }
  }

  Future<void> _delete(DrivingSession session) async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Delete session?'),
      content: Text(session.videoPath == null
          ? 'This removes the session from your driving history.'
          : 'This removes the session from history. Its video file stays on this device. To delete the video too, cancel and delete it from the session summary first.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))],
    ));
    if (confirmed != true) return;
    try {
      await SessionStorage().deleteSession(session.id);
      if (!mounted) return;
      setState(() => _sessions = SessionStorage().loadSessions());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session deleted.')));
    } catch (error, stackTrace) {
      debugPrint('Session deletion failed: $error\n$stackTrace');
      if (mounted) {
        setState(() => _sessions = SessionStorage().loadSessions());
        final message = error is StateError && error.message.toString().contains('old backup')
            ? 'Session removed from history, but its old backup could not be updated.'
            : 'Could not delete the session. Please try again.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: FutureBuilder<List<DrivingSession>>(
    future: _sessions,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const Center(child: Text('Could not load driving history.'));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final sessions = snapshot.data!;
      final totalMinutes = sessions.fold<int>(0, (total, session) => total + session.duration.inSeconds) ~/ 60;
      return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Text('Previous sessions', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
        const Text('Driving history', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 13),
        Text('Sessions saved on this phone.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 14),
        if (sessions.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('${sessions.length} sessions · $totalMinutes minutes total', style: const TextStyle(fontWeight: FontWeight.w600))),
        if (sessions.isEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('No recorded sessions yet', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Start a driving session before driving. Your completed sessions will appear here.', style: TextStyle(color: Colors.black54))])) else ...sessions.asMap().entries.map((entry) => SessionCard(session: entry.value, isMostRecent: entry.key == 0, onShare: () => _share(entry.value), onDelete: () => _delete(entry.value))),
        const SizedBox(height: 25), Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(9)), child: const Text('Saved sensor results are experimental.', style: TextStyle(fontSize: 12, color: Colors.black54))),
      ]));
    },
  )));
}
