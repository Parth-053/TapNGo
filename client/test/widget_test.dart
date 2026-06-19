import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// FIX: main.dart ki jagah app.dart ko import karein kyunki TapNGoApp ab wahan hai
import 'package:tapngo/app.dart'; 

void main() {
  testWidgets('App should build successfully smoke test', (WidgetTester tester) async {
    
    // Build our app and trigger a frame.
    // ProviderScope is required because we are using Riverpod
    await tester.pumpWidget(const ProviderScope(child: TapNGoApp()));

    // Verify that the TapNGoApp widget is successfully mounted
    expect(find.byType(TapNGoApp), findsOneWidget);
  });
}