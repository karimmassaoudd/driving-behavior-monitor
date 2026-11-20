import 'package:flutter/material.dart';

import '../models/driving_session.dart';
import '../screens/session_summary_screen.dart';
import 'app_widgets.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.session});
  final DrivingSession session;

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
              if (session.isMostRecent) const Chip(
                label: Text('Most recent', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ]),
            const SizedBox(height: 8),
            Text(session.date, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            Text(session.duration, style: const TextStyle(color: Colors.black54)),
          ]),
        ),
      ),
    );
  }
}
