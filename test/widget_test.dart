import 'package:flutter_test/flutter_test.dart';
import 'package:driving_behavior_monitor/main.dart';

void main() {
  testWidgets('Home screen shows the sample session button', (tester) async {
    await tester.pumpWidget(const DrivingBehaviorApp());
    expect(find.text('Preview sample session'), findsOneWidget);
  });
}
