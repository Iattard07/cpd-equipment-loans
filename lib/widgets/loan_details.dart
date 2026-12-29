import 'dart:io';

import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/item_heading.dart';
import 'package:material_ui/material_ui.dart';

String formatTime(BuildContext context, DateTime dt) {
  final formats = MaterialLocalizations.of(context);
  final date = formats.formatMediumDate(dt);
  final time = formats.formatTimeOfDay(TimeOfDay.fromDateTime(dt));
  return '$date at $time';
}

class LoanDetails extends StatelessWidget {
  final Loan loan;
  final String item;
  final String borrower;

  const LoanDetails({
    super.key,
    required this.loan,
    required this.item,
    required this.borrower,
  });

  @override
  Widget build(BuildContext context) {
    final heading = TextStyle(
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.primary,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Loan details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ItemHeading(itemId: loan.itemId, name: item),
          const SizedBox(height: 24),
          Text('Borrower', style: heading),
          Text(borrower),
          const SizedBox(height: 24),
          Text('Borrowed', style: heading),
          Text(formatTime(context, loan.borrowedDateTime)),
          const SizedBox(height: 24),
          Text(loan.overdue ? 'Overdue' : 'Due', style: heading),
          Text(formatTime(context, loan.dueDateTime)),
          const SizedBox(height: 24),
          Text('Condition photo', style: heading),
          if (loan.photoPath == null)
            const Text('No photo taken')
          else
            Image.file(
              File(loan.photoPath!),
              semanticLabel: '$item before the loan',
              errorBuilder: (context, error, stack) =>
                  const Text('Photo unavailable'),
            ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Return $item'),
          ),
        ],
      ),
    );
  }
}
