class DrivingSession {
  const DrivingSession({
    required this.name,
    required this.date,
    required this.duration,
    this.isMostRecent = false,
  });

  final String name;
  final String date;
  final String duration;
  final bool isMostRecent;
}

const sampleSessions = [
  DrivingSession(
    name: 'Session 1',
    date: '18 March 2026, 14:20',
    duration: '18 min 42 sec',
    isMostRecent: true,
  ),
  DrivingSession(
    name: 'Session 2',
    date: '15 March 2026, 09:10',
    duration: '12 min 05 sec',
  ),
  DrivingSession(
    name: 'Session 3',
    date: '11 March 2026, 17:35',
    duration: '25 min 16 sec',
  ),
];
