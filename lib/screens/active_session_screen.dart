import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

import 'session_summary_screen.dart';
import '../widgets/app_widgets.dart';
import '../widgets/session_video.dart';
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
    on CameraException catch (error) {
      widget.recorder.videoError = switch (error.code) {
        'AudioAccessDenied' || 'AudioAccessDeniedWithoutPrompt' || 'AudioAccessRestricted' => 'Microphone access is required to record video with sound. Check app permissions.',
        'CameraAccessDenied' || 'CameraAccessDeniedWithoutPrompt' || 'CameraAccessRestricted' => 'Camera access is required. Check app permissions.',
        _ => 'Could not start video. Check camera, microphone and storage.',
      };
    }
    catch (_) { widget.recorder.videoError = 'Could not start video. Check camera, microphone and storage.'; }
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
        _speedGauge(widget.recorder.speedKmh),
        const SizedBox(height: 10),
        const Text('Keep your phone secure. Do not use it while driving.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)), const SizedBox(height: 12),
        Text('Detected turns: ${widget.recorder.turningEvents}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), const SizedBox(height: 8),
        Text(widget.recorder.sensorsConnected ? 'Phone sensors connected' : 'Connecting to phone sensors…', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        Text(widget.recorder.locationActive ? 'GPS enabled' : 'GPS off', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        if (widget.recorder.locationError != null) Text(widget.recorder.locationError!, style: const TextStyle(color: Colors.white70)),
        if (widget.recorder.locationActive) TextButton(onPressed: () async { await widget.recorder.stopLocation(); if (mounted) setState(() => widget.recorder.locationError = 'GPS stopped for this session.'); }, child: const Text('Stop GPS after parking')),
        if (widget.recorder.video.recording) const Text('● Video recording', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        if (!widget.recorder.video.recording && widget.recorder.video.savedPath == null) const Text('Video off', style: TextStyle(color: Colors.white70, fontSize: 12)),
        if (widget.recorder.videoError != null) Text(widget.recorder.videoError!, style: const TextStyle(color: Colors.white70)),
        if (widget.recorder.video.savedPath != null) const Text('Video saved locally', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 14),
      if (!_videoBusy && widget.recorder.video.recording && widget.recorder.video.previewController != null) ...[
        const Text('Live camera', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(height: 220, width: double.infinity, child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: Colors.black, child: Center(child: CameraPreview(widget.recorder.video.previewController!))),
          Positioned(left: 8, right: 8, bottom: 8, child: DecoratedBox(decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(8)), child: Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(widget.recorder.recentTurns.isNotEmpty && DateTime.now().difference(widget.recorder.recentTurns.last) < const Duration(seconds: 4) ? 'Experimental turn detected' : 'Turn detection active · experimental', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
            Text(widget.recorder.speedKmh == null ? 'GPS speed unavailable' : '${widget.recorder.speedKmh!.round()} km/h · GPS estimate', style: const TextStyle(color: Colors.white, fontSize: 12)),
            const Text('Braking detection unavailable', style: TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 4),
            Row(children: [const Text('Phone motion ', style: TextStyle(color: Colors.white70, fontSize: 11)), Expanded(child: LinearProgressIndicator(value: (widget.recorder.motionActivity / 4).clamp(0, 1), minHeight: 4))]),
          ])))),
        ]))),
        const SizedBox(height: 14),
      ],
      if (!_videoBusy && widget.recorder.video.savedPath != null) ...[
        SessionVideo(path: widget.recorder.video.savedPath!, allowDelete: false),
        const SizedBox(height: 14),
      ],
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
      const Text('Video includes microphone audio. Camera and microphone permissions are needed. Start or stop only while parked.', style: TextStyle(fontSize: 12)),
      if (widget.recorder.video.savedPath == null) TextButton.icon(onPressed: _videoBusy || _stopping ? null : (widget.recorder.video.recording ? _stopVideo : _startVideo), icon: Icon(widget.recorder.video.recording ? Icons.stop : Icons.videocam), label: Text(widget.recorder.video.recording ? 'Stop video' : 'Start video')),
      const SizedBox(height: 10),
      PrimaryButton(label: _stopping ? 'Saving session...' : 'Stop session', onPressed: _stopping || _videoBusy ? () {} : _stop),
    ]))),
  );

  Widget _activity(String label, double value) => Padding(padding: const EdgeInsets.only(top: 8), child: Row(children: [SizedBox(width: 65, child: Text(label, style: const TextStyle(fontSize: 12))), Expanded(child: TweenAnimationBuilder<double>(tween: Tween(end: value), duration: const Duration(milliseconds: 400), builder: (context, amount, _) => LinearProgressIndicator(value: amount, minHeight: 6, borderRadius: BorderRadius.circular(4))))]));

  Widget _speedGauge(double? speed) => Column(children: [
    SizedBox(width: 112, height: 112, child: Stack(alignment: Alignment.center, children: [
      SizedBox.expand(child: CircularProgressIndicator(value: speed == null ? 0 : (speed / 180).clamp(0, 1), strokeWidth: 7, backgroundColor: Colors.white24, color: const Color(0xFFA8D8B5))),
      Column(mainAxisSize: MainAxisSize.min, children: [Text(speed == null ? '—' : speed.round().toString(), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)), const Text('km/h', style: TextStyle(color: Colors.white70))]),
    ])),
    const SizedBox(height: 6),
    Text(speed == null ? 'GPS speed unavailable' : 'GPS speed estimate', style: const TextStyle(color: Colors.white70, fontSize: 12)),
    const Text('Engine RPM unavailable', style: TextStyle(color: Colors.white54, fontSize: 12)),
  ]);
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
