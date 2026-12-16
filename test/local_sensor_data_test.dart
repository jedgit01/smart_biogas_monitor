import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_biogas_monitor/screens/history/history_screen.dart';
import 'package:smart_biogas_monitor/screens/home/home_screen.dart';
import 'package:smart_biogas_monitor/widgets/sensor_card.dart';

void main() {
  testWidgets('Home and History use local mock data without Firebase', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('LOCAL MOCK DATA'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SensorCard &&
            widget.title == 'Temperature' &&
            widget.value != '--',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Local mock history'), findsOneWidget);
    expect(find.text('Sensor History'), findsOneWidget);

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();
    expect(find.text('Select all'), findsOneWidget);

    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete selected'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
  });
}
