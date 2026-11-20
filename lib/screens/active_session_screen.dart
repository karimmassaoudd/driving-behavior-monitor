import 'package:flutter/material.dart';

import 'session_summary_screen.dart';
import '../widgets/app_widgets.dart';

class ActiveSessionScreen extends StatelessWidget {
  const ActiveSessionScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Text('PROTOTYPE SESSION', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
      const Text('Session preview', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 48),
      Container(width: double.infinity, padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(15)), child: const Column(children: [
        Text('●  Prototype only · no live detection', style: TextStyle(color: Color(0xFFCBDBCF), fontWeight: FontWeight.w600)), SizedBox(height: 20),
        Text('18:42', style: TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w700)), SizedBox(height: 14),
        Text('Keep your phone secure. Do not use it while driving.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)), SizedBox(height: 18),
        Text('Fixed sample timer · no recording', style: TextStyle(color: Colors.white54, fontSize: 12)),
      ])),
      const SizedBox(height: 14),
      const _MovementCard(),
      const SizedBox(height: 45),
      const _SafetyNote(),
      const SizedBox(height: 10),
      PrimaryButton(label: 'Stop session', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SessionSummaryScreen()))),
    ]))),
  );
}

class _MovementCard extends StatelessWidget {
  const _MovementCard();
  @override
  Widget build(BuildContext context) => Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFDFE2DC))), child: const Padding(padding: EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Planned movement types', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Illustrations—not live sensor detection.', style: TextStyle(color: Colors.black54, fontSize: 12)), SizedBox(height: 18),
    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_Movement(icon: Icons.trending_up, label: 'Speeding up'), _Movement(icon: Icons.car_repair, label: 'Braking'), _Movement(icon: Icons.turn_right, label: 'Turning')]), SizedBox(height: 12), Text('No movement data is collected in this prototype.', style: TextStyle(color: Colors.black45, fontSize: 11)),
  ])));
}
class _Movement extends StatelessWidget { const _Movement({required this.icon, required this.label}); final IconData icon; final String label; @override Widget build(BuildContext context) => Column(children: [Icon(icon, color: mutedGreen, size: 32), const SizedBox(height: 7), Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))]); }
class _SafetyNote extends StatelessWidget { const _SafetyNote(); @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(9)), child: const Text('Only stop the session after you have parked safely.', style: TextStyle(fontSize: 12, color: Colors.black54))); }
