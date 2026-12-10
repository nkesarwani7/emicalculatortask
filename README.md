# Loan EMI Calculator

A simple single-screen Flutter app that calculates the monthly EMI (Equated Monthly Installment) for a loan. This is a small Flutter assignment project.

## Features

- Inputs for **Loan Amount** (₹), **Interest Rate** (% per annum) and **Loan Tenure** (months).
- Calculates **Monthly EMI**, **Total Interest Payable** and **Total Payment** (principal + interest).
- Amounts shown in Indian Rupees with Indian digit grouping (e.g. ₹1,05,499.06).
- Input validation:
  - All fields are required.
  - Only numbers are accepted. Tenure must be a whole number of months.
  - Loan amount and tenure must be greater than zero. Interest rate can be 0% (interest-free) but not negative.
  - Interest rate can be at most 100% and tenure at most 600 months.
- **Reset** button clears the inputs and results.
- The layout works on both phones and wider screens.

## Technologies

- Flutter and Dart
- Standard Material widgets, with `StatefulWidget` and `setState` for state
- No third-party packages (only the Flutter team's `material_ui` and `cupertino_icons`)

## EMI Formula

```
EMI = P × R × (1 + R)^N / ((1 + R)^N - 1)
```

- **P**: principal loan amount
- **R**: monthly interest rate (annual rate / 12 / 100)
- **N**: loan tenure in months

For a 0% interest rate, the app uses `EMI = P / N` (the formula above would divide by zero).

## Running the App

Requires Dart SDK `^3.14.0` (tested with Flutter 3.50.1).

```bash
flutter pub get
flutter run
```

To run the analyzer and tests:

```bash
flutter analyze
flutter test
```

## Project Structure

```
lib/
├── main.dart                  # App entry point and theme
└── emi_calculator_screen.dart # Calculator screen, EMI formula and ₹ formatting
test/
└── widget_test.dart           # Unit and widget tests
```
