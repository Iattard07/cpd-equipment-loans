import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/item_heading.dart';
import 'package:material_ui/material_ui.dart';

class ItemDetails extends StatefulWidget {
  final String itemId;
  final String name;
  final Map<String, String> users;
  final List<Loan> loans;
  final Future<bool> Function(Loan loan) onBorrow;

  const ItemDetails({
    super.key,
    required this.itemId,
    required this.name,
    required this.users,
    required this.loans,
    required this.onBorrow,
  });

  @override
  State<ItemDetails> createState() {
    return _ItemDetailsState();
  }
}

class _ItemDetailsState extends State<ItemDetails> {
  String? userId;
  bool saving = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void borrow() async {
    if (saving) return;
    if (userId == null) {
      showMessage('Choose a user first.');
      return;
    }
    final problem = loanProblem(widget.loans, widget.itemId, userId!);
    if (problem != null) {
      showMessage(problem);
      return;
    }
    setState(() => saving = true);
    final now = DateTime.now();
    final loan = Loan(
      itemId: widget.itemId,
      userId: userId!,
      borrowedDateTime: now,
      dueDateTime: now.add(const Duration(hours: 48)),
    );
    final saved = await widget.onBorrow(loan);
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ItemHeading(itemId: widget.itemId, name: widget.name),
          const SizedBox(height: 28),
          if (widget.users.isEmpty)
            const Text('Add a borrower in Users before making a loan.')
          else ...[
            const Text(
              'Borrower',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'User',
                border: OutlineInputBorder(),
              ),
              isExpanded: true,
              items: widget.users.entries
                  .map(
                    (user) => DropdownMenuItem(
                      value: user.key,
                      child: Text(
                        '${user.value}   ·   ${user.key}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: saving
                  ? null
                  : (value) {
                      setState(() => userId = value);
                    },
            ),
            const SizedBox(height: 16),
            const Text('Loan period, 48 hours'),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: saving ? null : borrow,
              child: const Text('Borrow item'),
            ),
          ],
        ],
      ),
    );
  }
}
