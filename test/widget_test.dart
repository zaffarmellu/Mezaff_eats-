import 'package:flutter_test/flutter_test.dart';
import 'package:mezaff_eats/main.dart';

void main() {
  testWidgets('Mezaff Eats opens with food menu',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MezaffApp());

    expect(find.text('Mezaff Eats'), findsOneWidget);
    expect(find.text('Classic Burger'), findsOneWidget);
    expect(find.text('Cheese Pizza'), findsOneWidget);
    expect(find.text('French Fries'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsOneWidget);
  });
}
