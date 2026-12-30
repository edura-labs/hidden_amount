import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_amount/hidden_amount.dart';
import 'package:hidden_amount_example/main.dart';

void main() => testWidgets('the eye shows all amounts, and the card hides by itself', (tester) async {
      await tester.pumpWidget(const ExampleApp());
      expect(find.textContaining('₦ '), findsNothing);
      await tester.tap(find.byType(HideAmountsButton));
      await tester.pumpAndSettle();
      expect(find.text('₦ 248,500.00'), findsOneWidget);
      expect(find.text('€ 96.40'), findsOneWidget);
      expect(find.text('5399 8321 0047 4821'), findsNothing);
      await tester.tap(find.text('•••• •••• •••• 4821'));
      await tester.pumpAndSettle();
      expect(find.text('5399 8321 0047 4821'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('5399 8321 0047 4821'), findsNothing);
      expect(find.text('€ 96.40'), findsOneWidget);
    });
