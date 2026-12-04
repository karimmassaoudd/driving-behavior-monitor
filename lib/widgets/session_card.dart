import 'package:flutter/material.dart';

import '../models/driving_session.dart';
import '../screens/session_summary_screen.dart';
import 'app_widgets.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.session, required this.isMostRecent, required this.onShare, required this.onDelete});
  final DrivingSession session;
  final bool isMostRecent;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: Color(0xFFDEE2DA)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => SessionSummaryScreen(session: session),
        )),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(session.name, style: const TextStyle(color: mutedGreen, fontWeight: FontWeight.w700, fontSize: 12)),
              const Spacer(),
              if (isMostRecent) const Chip(
                label: Text('Most recent', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              PopupMenuButton<String>(
                tooltip: 'Session options',
                onSelected: (action) { if (action == 'share') { onShare(); } else if (action == 'delete') { onDelete(); } },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'share', child: Row(children: [Icon(Icons.share_outlined), SizedBox(width: 12), Text('Share')])),
                  PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline), SizedBox(width: 12), Text('Delete')])),
                ],
              ),
            ]),
            const SizedBox(height: 8),
            Text('${session.startedAt.day}/${session.startedAt.month}/${session.startedAt.year}, ${session.startedAt.hour.toString().padLeft(2, '0')}:${session.startedAt.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            Text('${session.duration.inMinutes} min ${session.duration.inSeconds.remainder(60).toString().padLeft(2, '0')} sec', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
      ),
    );
  }
}
