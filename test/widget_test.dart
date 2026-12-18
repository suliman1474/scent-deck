import 'package:flutter_test/flutter_test.dart';
import 'package:scent_deck/main.dart';

void main() {
  testWidgets('shows the ScentDeck placeholder', (tester) async {
    await tester.pumpWidget(const ScentDeckApp());

    expect(find.text('ScentDeck'), findsOneWidget);
  });
}
