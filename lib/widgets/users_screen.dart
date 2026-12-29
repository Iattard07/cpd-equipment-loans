import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/desk_tile.dart';
import 'package:equipment_loan_v1_starter_app/widgets/user_form.dart';
import 'package:material_ui/material_ui.dart';

class UsersScreen extends StatefulWidget {
  final Map<String, String> users;
  final List<Loan> loans;
  final Future<void> Function(Map<String, String> users) onSave;

  const UsersScreen({
    super.key,
    required this.users,
    required this.loans,
    required this.onSave,
  });

  @override
  State<UsersScreen> createState() {
    return _UsersScreenState();
  }
}

class _UsersScreenState extends State<UsersScreen> {
  bool saving = false;

  void openUser({String? id}) async {
    if (saving) return;
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserForm(
          users: widget.users,
          userId: id,
          hasLoans: widget.loans.any((loan) => loan.userId == id),
        ),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      saving = true;
    });
    await widget.onSave(updated);
    if (!mounted) return;
    setState(() {
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.users.entries.toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Add user',
            onPressed: () => openUser(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: Text('Tap + to add a user.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final user = entries[index];
                final count = widget.loans
                    .where((loan) => loan.userId == user.key)
                    .length;
                return DeskTile(
                  title: user.value,
                  subtitle: '${user.key}   ·   $count of 2 loans',
                  icon: Icons.person,
                  onTap: () => openUser(id: user.key),
                );
              },
            ),
    );
  }
}
