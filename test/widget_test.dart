import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_biogas_monitor/screens/home/home_screen.dart';

void main() {
  testWidgets('Home renders the Smart Biogas monitoring dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Smart Biogas Monitor'), findsOneWidget);
    expect(find.text('System Overview'), findsOneWidget);
    expect(find.textContaining('LOCAL MOCK DATA'), findsOneWidget);
  });
}
