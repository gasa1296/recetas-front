import 'package:flutter_test/flutter_test.dart';
import 'package:front/app.dart';

void main() {
  testWidgets('App boots', (WidgetTester tester) async {
    await tester.pumpWidget(const RecetasApp());
    expect(find.text('Recetas'), findsOneWidget);
  });
}
