import 'package:flutter/material.dart';

import 'active_session_screen.dart';
import 'driving_history_screen.dart';
import '../services/session_recorder.dart';
import '../widgets/app_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _starting = false;

  Future<void> _startSession() async {
    setState(() => _starting = true);
    final recorder = SessionRecorder();
    final sensorsReady = await recorder.start();
    if (!mounted) return;
    setState(() => _starting = false);
    if (!sensorsReady) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(recorder.errorMessage!)));
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ActiveSessionScreen(recorder: recorder)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _TopRow(label: 'DRIVING RESEARCH'),
            const SizedBox(height: 8),
            const Text('Driving Behavior Monitor', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            const CarIllustration(),
            const SizedBox(height: 6),
            const Text('Illustrative image · not a recorded journey', style: TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 18),
            const Text('Record your phone’s movements during a driving session, then review them afterwards.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 14),
            const Text('Explore speeding up, braking and turning.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(12)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Before you begin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                SizedBox(height: 10),
                Text('Start the session before driving. Do not use the app while driving.', style: TextStyle(color: Colors.white70)),
              ]),
            ),
            const SizedBox(height: 16),
            const _Notice(text: 'Sample-data prototype. No phone sensors are recording.'),
            const SizedBox(height: 35),
            PrimaryButton(label: _starting ? 'Checking phone sensors...' : 'Start driving session', onPressed: _starting ? () {} : _startSession),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, height: 48, child: OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrivingHistoryScreen())),
              style: OutlinedButton.styleFrom(foregroundColor: darkGreen, side: const BorderSide(color: Color(0xFFDBDFD7)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('View driving history'),
            )),
          ]),
        ),
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
    const CircleAvatar(radius: 17, backgroundColor: darkGreen, child: Text('DB', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
    const Spacer(),
    Text(label, style: const TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)),
  ]);
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(10)),
    child: Text(text, style: const TextStyle(color: Colors.black54, fontSize: 12)),
  );
}
