import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:thirukkural/providers/favorites_provider.dart';
import 'package:thirukkural/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => FavoritesProvider(),
        child: const ThirukkuralApp(),
      ),
    );
    // Verify the app title renders
    expect(find.text('திருக்குறள்'), findsOneWidget);
    expect(find.text('Thirukkural'), findsOneWidget);
  });
}
