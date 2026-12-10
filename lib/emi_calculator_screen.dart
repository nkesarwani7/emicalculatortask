import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Calculates the monthly EMI using the reducing-balance formula:
/// EMI = P × R × (1 + R)^N / ((1 + R)^N - 1)
///
/// [principal] is the loan amount, [annualRate] is the yearly interest rate
/// in percent and [months] is the loan tenure in months.
double calculateEmi(double principal, double annualRate, int months) {
  final monthlyRate = annualRate / 12 / 100;

  // With 0% interest the formula divides by zero, so the EMI is simply
  // the principal split equally across all months.
  if (monthlyRate == 0) {
    return principal / months;
  }

  final factor = pow(1 + monthlyRate, months);
  return principal * monthlyRate * factor / (factor - 1);
}

/// Formats a number as Indian Rupees with Indian digit grouping,
/// e.g. 1234567.5 -> ₹12,34,567.50
String formatRupees(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  var wholePart = parts[0];
  final decimalPart = parts[1];

  if (wholePart.length > 3) {
    // The last 3 digits form one group, the rest are grouped in pairs.
    final lastThree = wholePart.substring(wholePart.length - 3);
    var remaining = wholePart.substring(0, wholePart.length - 3);
    final groups = <String>[];
    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.insert(0, remaining);
    }
    wholePart = '${groups.join(',')},$lastThree';
  }

  return '₹$wholePart.$decimalPart';
}

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key});

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _tenureController = TextEditingController();

  // Results are null until a successful calculation.
  double? _monthlyEmi;
  double? _totalInterest;
  double? _totalPayment;

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  // ---------- Validation ----------

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the loan amount';
    }
    final amount = double.tryParse(value.trim());
    if (amount == null) {
      return 'Please enter a valid number';
    }
    if (amount <= 0) {
      return 'Loan amount must be greater than zero';
    }
    return null;
  }

  String? _validateRate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the interest rate';
    }
    final rate = double.tryParse(value.trim());
    if (rate == null) {
      return 'Please enter a valid number';
    }
    // 0% is allowed (interest-free loan); calculateEmi handles it safely.
    if (rate < 0) {
      return 'Interest rate cannot be negative';
    }
    if (rate > 100) {
      return 'Interest rate cannot be more than 100%';
    }
    return null;
  }

  String? _validateTenure(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the loan tenure';
    }
    final months = int.tryParse(value.trim());
    if (months == null) {
      return 'Please enter a whole number of months';
    }
    if (months <= 0) {
      return 'Loan tenure must be greater than zero';
    }
    if (months > 600) {
      return 'Loan tenure cannot be more than 600 months';
    }
    return null;
  }

  // ---------- Actions ----------

  void _calculate() {
    // Hide the keyboard.
    FocusScope.of(context).unfocus();

    // Runs all validators; shows error messages if any fail.
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _monthlyEmi = null;
      });
      return;
    }

    final principal = double.parse(_amountController.text.trim());
    final annualRate = double.parse(_rateController.text.trim());
    final months = int.parse(_tenureController.text.trim());

    final emi = calculateEmi(principal, annualRate, months);
    final totalPayment = emi * months;

    setState(() {
      _monthlyEmi = emi;
      _totalPayment = totalPayment;
      _totalInterest = totalPayment - principal;
    });
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    _amountController.clear();
    _rateController.clear();
    _tenureController.clear();
    _formKey.currentState!.reset(); // clears validation messages
    setState(() {
      _monthlyEmi = null;
      _totalInterest = null;
      _totalPayment = null;
    });
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan EMI Calculator'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            // Keeps the layout readable on tablets and wide screens.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInputCard(),
                  const SizedBox(height: 16),
                  if (_monthlyEmi != null) _buildResultCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount (₹)',
                  hintText: 'e.g. 500000',
                  prefixIcon: Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                // Only allow digits and at most one decimal point.
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                textInputAction: TextInputAction.next,
                validator: _validateAmount,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rateController,
                decoration: const InputDecoration(
                  labelText: 'Interest Rate (% per annum)',
                  hintText: 'e.g. 8.5',
                  prefixIcon: Icon(Icons.percent),
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                textInputAction: TextInputAction.next,
                validator: _validateRate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tenureController,
                decoration: const InputDecoration(
                  labelText: 'Loan Tenure (months)',
                  hintText: 'e.g. 60',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                // Tenure is a whole number of months.
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _calculate(),
                validator: _validateTenure,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('Calculate EMI'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Monthly EMI',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              formatRupees(_monthlyEmi!),
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const Divider(height: 32),
            _buildResultRow('Total Interest Payable', _totalInterest!),
            const SizedBox(height: 8),
            _buildResultRow(
              'Total Payment\n(Principal + Interest)',
              _totalPayment!,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, double value) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyLarge)),
        Text(
          formatRupees(value),
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
