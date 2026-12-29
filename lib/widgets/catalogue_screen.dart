import 'package:equipment_loan_v1_starter_app/model/equipment.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/desk_tile.dart';
import 'package:equipment_loan_v1_starter_app/widgets/item_details.dart';
import 'package:material_ui/material_ui.dart';

class CatalogueScreen extends StatefulWidget {
  final Map<String, String> equipment;
  final Map<String, String> users;
  final List<Loan> loans;
  final Future<bool> Function(Loan loan) onBorrow;

  const CatalogueScreen({
    super.key,
    required this.equipment,
    required this.users,
    required this.loans,
    required this.onBorrow,
  });

  @override
  State<CatalogueScreen> createState() {
    return _CatalogueScreenState();
  }
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  void openItem(String id, int reminderId) async {
    final borrowed = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemDetails(
          itemId: id,
          reminderId: reminderId,
          name: widget.equipment[id]!,
          users: widget.users,
          loans: widget.loans,
          onBorrow: widget.onBorrow,
        ),
      ),
    );
    if (!mounted || borrowed != true) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.equipment.entries.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final item = entries[index];
          final onLoan = widget.loans.any((loan) => loan.itemId == item.key);
          return DeskTile(
            title: item.value,
            subtitle: '${item.key}   ·   ${onLoan ? 'On loan' : 'Available'}',
            icon: equipmentIcons[item.key] ?? Icons.inventory_2,
            onTap: onLoan ? null : () => openItem(item.key, index + 1),
          );
        },
      ),
    );
  }
}
