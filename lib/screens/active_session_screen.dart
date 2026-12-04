import 'dart:async';
import 'package:flutter/material.dart';

import 'session_summary_screen.dart';
import '../widgets/app_widgets.dart';
import '../services/session_recorder.dart';
import '../services/session_storage.dart';

class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({super.key, required this.recorder});
  final SessionRecorder recorder;
  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> with WidgetsBindingObserver {
  late final Timer _timer;
  bool _stopping = false;
  bool _videoBusy = false;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); }); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); _timer.cancel(); if (!_stopping) widget.recorder.cancel(); super.dispose(); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && widget.recorder.locationActive) {
      widget.recorder.stopLocation();
      widget.recorder.locationError = 'GPS stopped because the app left the foreground.';
    }
    if (state != AppLifecycleState.resumed && widget.recorder.video.recording) {
      _stopVideo();
    }
  }
  Future<void> _startVideo() async {
    setState(() => _videoBusy = true);
    try { await widget.recorder.video.start(); }
    catch (_) { widget.recorder.videoError = 'Camera unavailable or permission denied. Check permissions and storage.'; }
    if (mounted) setState(() => _videoBusy = false);
  }
  Future<void> _stopVideo() async {
    if (_videoBusy) return;
    if (mounted) setState(() => _videoBusy = true);
    try { await widget.recorder.video.stop(); }
    catch (_) { widget.recorder.videoError = 'Video could not be saved. Check storage.'; }
    if (mounted) setState(() => _videoBusy = false);
  }
  String _time(Duration value) => '${value.inMinutes.remainder(60).toString().padLeft(2, '0')}:${value.inSeconds.remainder(60).toString().padLeft(2, '0')}';
  Future<void> _stop() async { setState(() => _stopping = true); final session = await widget.recorder.stop(); await SessionStorage().saveSession(session); if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SessionSummaryScreen(session: session))); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Text('Active session', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
      const Text('Driving session', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      Container(width: double.infinity, padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(15)), child: Column(children: [
        const Text('●  Recording sensor data', style: TextStyle(color: Color(0xFFCBDBCF), fontWeight: FontWeight.w600)), const SizedBox(height: 20),
        Text(_time(widget.recorder.elapsed), style: const TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w700)), const SizedBox(height: 14),
        const Text('Keep your phone secure. Do not use it while driving.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)), const SizedBox(height: 12),
        Text('Detected turns: ${widget.recorder.turningEvents}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), const SizedBox(height: 8),
        Text(widget.recorder.sensorsConnected ? 'Phone sensors connected' : 'Connecting to phone sensors…', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        Text(widget.recorder.locationActive ? 'GPS enabled' : 'GPS off', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        if (widget.recorder.locationError != null) Text(widget.recorder.locationError!, style: const TextStyle(color: Colors.white70)),
        if (widget.recorder.locationActive) TextButton(onPressed: () async { await widget.recorder.stopLocation(); if (mounted) setState(() => widget.recorder.locationError = 'GPS stopped for this session.'); }, child: const Text('Stop GPS after parking')),
        if (widget.recorder.video.recording) const Text('● Video recording', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        if (widget.recorder.videoError != null) Text(widget.recorder.videoError!, style: const TextStyle(color: Colors.white70)),
        if (widget.recorder.video.savedPath != null) const Text('Video saved locally', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Sensor activity', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Phone motion · experimental', style: TextStyle(fontSize: 12)),
        _activity('Motion', (widget.recorder.motionActivity / 4).clamp(0, 1)),
        _activity('Rotation', (widget.recorder.rotationActivity / 1.5).clamp(0, 1)),
      ]))),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent events', style: TextStyle(fontWeight: FontWeight.bold)),
        if (widget.recorder.recentTurns.isEmpty) const Text('No turns detected yet.', style: TextStyle(fontSize: 12))
        else ...widget.recorder.recentTurns.reversed.take(3).map((time) => Text('${_time(time.difference(widget.recorder.startedAt!))} · Turn detected', style: const TextStyle(fontSize: 12))),
      ]))),
      const _MovementCard(),
      const SizedBox(height: 20),
      const _SafetyNote(),
      const Text('Optional silent video uses camera storage and battery. Start or stop only while parked.', style: TextStyle(fontSize: 12)),
      if (widget.recorder.video.savedPath == null) TextButton.icon(onPressed: _videoBusy || _stopping ? null : (widget.recorder.video.recording ? _stopVideo : _startVideo), icon: Icon(widget.recorder.video.recording ? Icons.stop : Icons.videocam), label: Text(widget.recorder.video.recording ? 'Stop video' : 'Start video')),
      const SizedBox(height: 10),
      PrimaryButton(label: _stopping ? 'Saving session...' : 'Stop session', onPressed: _stopping || _videoBusy ? () {} : _stop),
    ]))),
  );

  Widget _activity(String label, double value) => Padding(padding: const EdgeInsets.only(top: 8), child: Row(children: [SizedBox(width: 65, child: Text(label, style: const TextStyle(fontSize: 12))), Expanded(child: TweenAnimationBuilder<double>(tween: Tween(end: value), duration: const Duration(milliseconds: 400), builder: (context, amount, _) => LinearProgressIndicator(value: amount, minHeight: 6, borderRadius: BorderRadius.circular(4))))]));
}

class _MovementCard extends StatelessWidget {
  const _MovementCard();
  @override
  Widget build(BuildContext context) => Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)), child: const Padding(padding: EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Movement detection', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Turn detection is experimental.', style: TextStyle(fontSize: 12)), SizedBox(height: 18),
    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_Movement(icon: Icons.trending_up, label: 'Speeding up'), _Movement(icon: Icons.car_repair, label: 'Braking'), _Movement(icon: Icons.turn_right, label: 'Turning')]), SizedBox(height: 12), Text('Speeding up and braking: unavailable', style: TextStyle(fontSize: 11)),
  ])));
}
class _Movement extends StatelessWidget { const _Movement({required this.icon, required this.label}); final IconData icon; final String label; @override Widget build(BuildContext context) => Column(children: [Icon(icon, color: mutedGreen, size: 32), const SizedBox(height: 7), Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))]); }
class _SafetyNote extends StatelessWidget { const _SafetyNote(); @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(9)), child: const Text('Only stop the session after you have parked safely.', style: TextStyle(fontSize: 12, color: Colors.black54))); }
