import 'package:flutter_test/flutter_test.dart';
import 'package:iqbal_traders/main.dart';
import 'package:provider/provider.dart';
import 'package:iqbal_traders/providers/business_provider.dart';

void main() {
  testWidgets('App loads without crash', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BusinessProvider(),
        child: const IqbalTradersApp(),
      ),
    );
    expect(find.byType(IqbalTradersApp), findsOneWidget);
  });
}
