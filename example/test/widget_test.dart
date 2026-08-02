import 'package:flutter_test/flutter_test.dart';

import 'package:wallpapers_kit_example/main.dart';

void main() {
  testWidgets('renders the app bar and theme toggle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    // A single pump (not pumpAndSettle): the grid's network images never
    // resolve in a test environment, so settling would hang.
    await tester.pump();

    expect(find.text('wallpapers_kit'), findsOneWidget);
    expect(find.byTooltip('Toggle light/dark theme'), findsOneWidget);
    expect(find.byTooltip('Favorites'), findsOneWidget);
  });
}
