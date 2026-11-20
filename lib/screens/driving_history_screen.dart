import 'package:flutter/material.dart';

import '../models/driving_session.dart';
import '../widgets/app_widgets.dart';
import '../widgets/session_card.dart';

class DrivingHistoryScreen extends StatelessWidget {
  const DrivingHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Text('PREVIOUS SESSIONS', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
    const Text('Driving history', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 13), const Text('Select a session to view its sample summary.', style: TextStyle(color: Colors.black54)), const SizedBox(height: 14), const CarIllustration(), const SizedBox(height: 6), const Text('Illustrative image · not a recorded journey', style: TextStyle(fontSize: 11, color: Colors.black54)), const SizedBox(height: 14),
    ...sampleSessions.map((session) => SessionCard(session: session)), const SizedBox(height: 25),
    Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(9)), child: const Text('All sessions shown here use sample data.', style: TextStyle(fontSize: 12, color: Colors.black54))),
  ]))));
}
