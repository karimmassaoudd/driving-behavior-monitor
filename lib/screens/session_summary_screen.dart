import 'package:flutter/material.dart';

import '../models/driving_session.dart';
import '../widgets/app_widgets.dart';
import 'driving_history_screen.dart';

class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({super.key, this.session});
  final DrivingSession? session;
  @override
  Widget build(BuildContext context) {
    final current = session ?? sampleSessions.first;
    return Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Text('SESSION COMPLETE', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
      const Text('Session summary', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 9), Text('${current.name} · ${current.date}', style: const TextStyle(color: Colors.black54)), const SizedBox(height: 12),
      Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(10)), child: const Text('Sample data only. These are not real sensor results or driving scores.', style: TextStyle(fontSize: 12, color: Colors.black54))),
      const SizedBox(height: 12),
      Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(13)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Session duration', style: TextStyle(color: Colors.white70)), SizedBox(height: 5), Text('18 minutes and 42 seconds', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))])),
      const SizedBox(height: 12), const Text('Example counts only. Rules for what counts as one event still need to be developed and tested.', style: TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(height: 12),
      const _EventCard(number: '4', title: 'Acceleration events', description: 'Example moments when the car speeds up.'),
      const _EventCard(number: '3', title: 'Braking events', description: 'Example moments when the car slows down while braking.'),
      const _EventCard(number: '8', title: 'Turning events', description: 'Example moments when the car changes direction.'),
      const SizedBox(height: 65), PrimaryButton(label: 'View driving history', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrivingHistoryScreen()))),
    ]))));
  }
}

class _EventCard extends StatelessWidget { const _EventCard({required this.number, required this.title, required this.description}); final String number, title, description; @override Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 9), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: const BorderSide(color: Color(0xFFDFE2DC))), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [SizedBox(width: 42, child: Text(number, style: const TextStyle(fontSize: 31, fontWeight: FontWeight.w700, color: mutedGreen))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(description, style: const TextStyle(color: Colors.black54, fontSize: 13))]))]))); }
