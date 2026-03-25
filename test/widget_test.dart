import 'package:flutter_test/flutter_test.dart';
import 'package:vision_guard/main.dart';

void main() {
  testWidgets('App loads test', (WidgetTester tester) async {
    await tester.pumpWidget(const VisionGuardApp());
    expect(find.byType(VisionGuardApp), findsOneWidget);
  });
}