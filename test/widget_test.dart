import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:daybook_flutter/main.dart';
import 'package:daybook_flutter/state/app_state.dart';

void main() {
  testWidgets('Daybook App compile and load smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => AppState(),
        child: const DaybookApp(),
      ),
    );

    // Verify that the timeline or intro screens compile and draw
    expect(find.byType(DaybookApp), findsOneWidget);
  });
}
