import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emicalculatortask/emi_calculator_screen.dart';
import 'package:emicalculatortask/main.dart';

void main() {
  group('calculateEmi', () {
    test('matches the standard formula', () {
      // ₹1,00,000 at 10% for 12 months -> ₹8,791.59
      expect(calculateEmi(100000, 10, 12), closeTo(8791.59, 0.01));
    });

    test('handles zero interest without dividing by zero', () {
      expect(calculateEmi(12000, 0, 12), 1000);
    });
  });

  group('formatRupees', () {
    test('uses Indian digit grouping', () {
      expect(formatRupees(999), '₹999.00');
      expect(formatRupees(100000), '₹1,00,000.00');
      expect(formatRupees(12345678.9), '₹1,23,45,678.90');
    });
  });

  testWidgets('shows validation messages for empty fields', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Calculate EMI'));
    await tester.pump();

    expect(find.text('Please enter the loan amount'), findsOneWidget);
    expect(find.text('Please enter the interest rate'), findsOneWidget);
    expect(find.text('Please enter the loan tenure'), findsOneWidget);
  });

  testWidgets('shows zero-value validation messages', (tester) async {
    await tester.pumpWidget(const MyApp());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '0');
    await tester.enterText(fields.at(1), '0');
    await tester.enterText(fields.at(2), '0');
    await tester.tap(find.text('Calculate EMI'));
    await tester.pump();

    expect(find.text('Loan amount must be greater than zero'), findsOneWidget);
    expect(find.text('Loan tenure must be greater than zero'), findsOneWidget);
    // 0% interest is valid, so no error for the rate field.
    expect(find.text('Interest rate cannot be negative'), findsNothing);
  });

  testWidgets('calculates EMI for 0% interest', (tester) async {
    await tester.pumpWidget(const MyApp());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '12000');
    await tester.enterText(fields.at(1), '0');
    await tester.enterText(fields.at(2), '12');
    await tester.tap(find.text('Calculate EMI'));
    await tester.pump();

    expect(find.text('₹1,000.00'), findsOneWidget); // EMI = 12000 / 12
    expect(find.text('₹0.00'), findsOneWidget); // no interest
    expect(find.text('₹12,000.00'), findsOneWidget);
  });

  testWidgets('rejects interest rate above 100%', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextFormField).at(1), '101');
    await tester.tap(find.text('Calculate EMI'));
    await tester.pump();

    expect(find.text('Interest rate cannot be more than 100%'), findsOneWidget);
  });

  testWidgets('calculates EMI and resets', (tester) async {
    await tester.pumpWidget(const MyApp());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '100000');
    await tester.enterText(fields.at(1), '10');
    await tester.enterText(fields.at(2), '12');
    await tester.tap(find.text('Calculate EMI'));
    await tester.pump();

    expect(find.text('Monthly EMI'), findsOneWidget);
    expect(find.text('₹8,791.59'), findsOneWidget);
    expect(find.text('₹5,499.06'), findsOneWidget);
    expect(find.text('₹1,05,499.06'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();

    expect(find.text('Monthly EMI'), findsNothing);
    expect(find.text('100000'), findsNothing);
  });
}
