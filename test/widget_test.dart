import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sir_tracker/main.dart';
import 'package:sir_tracker/state/sir_store.dart';

void main() {
  testWidgets('SIR Tracker loads dashboard and toggles language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = SirStore();
    await store.init();

    await tester.pumpWidget(SirTrackerApp(store: store));
    await tester.pumpAndSettle();

    // Default Bengali title
    expect(find.text('এসআইআর ট্র্যাকার'), findsOneWidget);

    // Toggle to English
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('SIR Tracker'), findsOneWidget);
    expect(find.text('Request Overview'), findsOneWidget);
  });
}
