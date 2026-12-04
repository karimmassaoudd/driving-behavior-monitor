import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/driving_session.dart';
import '../widgets/app_widgets.dart';
import '../widgets/session_video.dart';
import 'driving_history_screen.dart';

class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({super.key, required this.session});
  final DrivingSession session;
  String _duration(Duration value) => '${value.inMinutes} minutes and ${value.inSeconds.remainder(60)} seconds';
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Text('Session complete', style: TextStyle(fontSize: 10, letterSpacing: 1, color: mutedGreen, fontWeight: FontWeight.bold)), const Spacer(), TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Home'))]),
    const Text('Session summary', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 9),
    Text('${session.name} · ${session.startedAt.day}/${session.startedAt.month}/${session.startedAt.year}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 12),
    Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: softGreen, borderRadius: BorderRadius.circular(10)), child: const Text('Experimental sensor results only. They are not driving scores or a measurement of driving quality.', style: TextStyle(fontSize: 12, color: Colors.black54))), const SizedBox(height: 12),
    Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: darkGreen, borderRadius: BorderRadius.circular(13)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Session duration', style: TextStyle(color: Colors.white70)), const SizedBox(height: 5), Text(_duration(session.duration), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))])), const SizedBox(height: 12),
    Text('Turn detection is experimental. Speeding up and braking are unavailable.', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 12),
    const _EventCard(number: '—', title: 'Acceleration events', description: 'Not available yet: phone orientation calibration is required.'),
    const _EventCard(number: '—', title: 'Braking events', description: 'Not available yet: phone orientation calibration is required.'),
    _EventCard(number: '${session.turningEvents}', title: 'Turning events', description: 'Experimental moments of filtered phone rotation.'),
    const SizedBox(height: 12),
    const Text('Journey events', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    const SizedBox(height: 8),
    if (session.turnTimestamps == null)
      const Text('Event times were not recorded for this older session.')
    else if (session.turnTimestamps!.isEmpty)
      const Text('No turning events were detected.')
    else
      ...session.turnTimestamps!.map((time) {
        final elapsed = time.difference(session.startedAt);
        final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
        final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
        final nearby = session.locationNear(time);
        return ListTile(leading: const Icon(Icons.turn_right, color: mutedGreen), title: Text('Turning event detected at $minutes:$seconds'), subtitle: Text(nearby == null ? 'Experimental phone rotation detection · location unavailable' : 'Approximate location: ${nearby.latitude.toStringAsFixed(5)}, ${nearby.longitude.toStringAsFixed(5)} (±${nearby.accuracy.round()} m)'), contentPadding: EdgeInsets.zero);
      }),
    if (session.locations.isNotEmpty) ...[
      const SizedBox(height: 16),
      const Text('Recorded route', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const Text('Map requires internet. Gaps can occur when GPS is unavailable.', style: TextStyle(fontSize: 12)),
      SizedBox(height: 240, child: FlutterMap(options: MapOptions(initialCenter: LatLng(session.locations.first.latitude, session.locations.first.longitude), initialZoom: 13, initialCameraFit: session.locations.length > 1 ? CameraFit.coordinates(coordinates: session.locations.map((p) => LatLng(p.latitude, p.longitude)).toList(), padding: const EdgeInsets.all(24)) : null), children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.driving_behavior_monitor'),
        PolylineLayer(polylines: [Polyline(points: session.locations.map((p) => LatLng(p.latitude, p.longitude)).toList(), strokeWidth: 4, color: darkGreen)]),
        MarkerLayer(markers: [Marker(point: LatLng(session.locations.first.latitude, session.locations.first.longitude), child: const Icon(Icons.location_on, color: darkGreen))]),
        ExpandableAttributionLayer(expandedBuilder: (_) => const Text('© OpenStreetMap contributors')),
      ])),
    ],
    if (session.videoPath != null) SessionVideo(path: session.videoPath!),
    const SizedBox(height: 65), PrimaryButton(label: 'View driving history', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DrivingHistoryScreen()))),
  ]))));
}
class _EventCard extends StatelessWidget { const _EventCard({required this.number, required this.title, required this.description}); final String number, title, description; @override Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 9), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [SizedBox(width: 42, child: Text(number, style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 3), Text(description, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13))]))]))); }
