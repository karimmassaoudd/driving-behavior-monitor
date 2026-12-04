import 'package:flutter/material.dart';
import '../models/driving_session.dart';
import '../services/session_storage.dart';
import '../widgets/app_widgets.dart';
import '../widgets/session_card.dart';

class DrivingHistoryScreen extends StatelessWidget {
  const DrivingHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: FutureBuilder<List<DrivingSession>>(
    future: SessionStorage().loadSessions(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final sessions = snapshot.data!;
      final totalMinutes = sessions.fold<int>(0, (total, session) => total + session.duration.inSeconds) ~/ 60;
      return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Text('Previous sessions', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
        const Text('Driving history', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 13),
        Text('Sessions saved on this phone.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 14),
        if (sessions.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text('${sessions.length} sessions · $totalMinutes minutes total', style: const TextStyle(fontWeight: FontWeight.w600))),
        if (sessions.isEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('No recorded sessions yet', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Start a driving session before driving. Your completed sessions will appear here.', style: TextStyle(color: Colors.black54))])) else ...sessions.asMap().entries.map((entry) => SessionCard(session: entry.value, isMostRecent: entry.key == 0)),
        const SizedBox(height: 25), Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(9)), child: const Text('Saved sensor results are experimental.', style: TextStyle(fontSize: 12, color: Colors.black54))),
      ]));
    },
  )));
}
