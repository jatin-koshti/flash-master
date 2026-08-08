import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flashmaster/main.dart';
import 'package:flashmaster/providers/flashcard_provider.dart';
import 'package:flashmaster/providers/theme_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('FlashMasterApp smoke test renders title', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => FlashcardProvider()),
        ],
        child: const FlashMasterApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 1));

    // Verify FlashMaster title appears in app bar
    expect(find.text('FlashMaster'), findsOneWidget);
  });
}
