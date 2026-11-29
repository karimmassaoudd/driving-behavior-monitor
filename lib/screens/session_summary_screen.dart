import 'package:flutter/material.dart';
import '../models/driving_session.dart';
import '../widgets/app_widgets.dart';
import 'driving_history_screen.dart';

class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({super.key, required this.session});
  final DrivingSession session;
  String _duration(Duration value) => '${value.inMinutes} minutes and ${value.inSeconds.remainder(60)} seconds';
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Text('SESSION COMPLETE', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
    const Text('Session summary', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 9),
    Text('${session.name} · ${session.startedAt.day}/${session.startedAt.month}/${session.startedAt.year}', style: const TextStyle(color: Colors.black54)), const SizedBox(height: 12),
    Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(10)), child: const Text('Experimental sensor results only. They are not driving scores or a measurement of driving quality.', style: TextStyle(fontSize: 12, color: Colors.black54))), const SizedBox(height: 12),
    Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(13)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Session duration', style: TextStyle(color: Colors.white70)), const SizedBox(height: 5), Text(_duration(session.duration), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))])), const SizedBox(height: 12),
    const Text('Turning uses filtered gyroscope movement with a cooldown. Acceleration and braking need phone-position calibration, so they are not shown as counts yet.', style: TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(height: 12),
    const _EventCard(number: '—', title: 'Acceleration events', description: 'Not available yet: phone orientation calibration is required.'),
    const _EventCard(number: '—', title: 'Braking events', description: 'Not available yet: phone orientation calibration is required.'),
    _EventCard(number: '${session.turningEvents}', title: 'Turning events', description: 'Experimental moments of filtered phone rotation.'),
    const SizedBox(height: 65), PrimaryButton(label: 'View driving history', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrivingHistoryScreen()))),
  ]))));
}
class _EventCard extends StatelessWidget { const _EventCard({required this.number, required this.title, required this.description}); final String number, title, description; @override Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 9), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: const BorderSide(color: Color(0xFFDFE2DC))), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [SizedBox(width: 42, child: Text(number, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: mutedGreen))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(description, style: const TextStyle(color: Colors.black54, fontSize: 13))]))]))); }
