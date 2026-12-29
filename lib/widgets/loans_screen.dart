import 'package:equipment_loan_v1_starter_app/model/equipment.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/loan_details.dart';
import 'package:material_ui/material_ui.dart';

class LoansScreen extends StatefulWidget {
  final List<Loan> loans;
  final Map<String, String> equipment;
  final Map<String, String> users;
  final Future<bool> Function(Loan loan) onReturn;

  const LoansScreen({
    super.key,
    required this.loans,
    required this.equipment,
    required this.users,
    required this.onReturn,
  });

  @override
  State<LoansScreen> createState() {
    return _LoansScreenState();
  }
}

class _LoansScreenState extends State<LoansScreen> {
  bool saving = false;

  void returnItem(Loan loan) async {
    if (saving) return;
    setState(() => saving = true);
    await widget.onReturn(loan);
    if (!mounted) return;
    setState(() => saving = false);
  }

  void openLoan(Loan loan, String item, String borrower) async {
    final returned = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            LoanDetails(loan: loan, item: item, borrower: borrower),
      ),
    );
    if (!mounted) return;
    if (returned == true) returnItem(loan);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active loans')),
      body: widget.loans.isEmpty
          ? const Center(child: Text('No active loans'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.loans.length,
              itemBuilder: (context, index) {
                final loan = widget.loans[index];
                final item = widget.equipment[loan.itemId] ?? loan.itemId;
                final borrower =
                    '${widget.users[loan.userId]}   ·   ${loan.userId}';
                final due = formatTime(context, loan.dueDateTime);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              equipmentIcons[loan.itemId] ?? Icons.inventory_2,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(borrower),
                        Text(loan.overdue ? 'Overdue since $due' : 'Due $due'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: saving
                                    ? null
                                    : () => openLoan(loan, item, borrower),
                                child: const Text('View details'),
                              ),
                            ),
                            Expanded(
                              child: TextButton(
                                onPressed: saving
                                    ? null
                                    : () => returnItem(loan),
                                child: Text('Return $item'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
