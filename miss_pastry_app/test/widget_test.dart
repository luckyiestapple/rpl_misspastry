import 'package:flutter_test/flutter_test.dart';
import 'package:miss_pastry_app/main.dart';

void main() {
  testWidgets('LoginScreen renders Miss Pastry title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Miss Pastry'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
