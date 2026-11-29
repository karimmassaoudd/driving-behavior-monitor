import 'package:flutter_test/flutter_test.dart';
import 'package:driving_behavior_monitor/main.dart';

void main() {
  testWidgets('Home screen shows the start session button', (tester) async {
    await tester.pumpWidget(const DrivingBehaviorApp());
    expect(find.text('Start driving session'), findsOneWidget);
  });
}
