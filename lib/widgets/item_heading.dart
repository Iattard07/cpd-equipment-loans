import 'package:equipment_loan_v1_starter_app/model/equipment.dart';
import 'package:material_ui/material_ui.dart';

class ItemHeading extends StatelessWidget {
  final String itemId;
  final String name;

  const ItemHeading({super.key, required this.itemId, required this.name});

  @override
  Widget build(BuildContext context) {
    final colours = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: colours.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            equipmentIcons[itemId] ?? Icons.inventory_2,
            color: colours.primary,
            size: 44,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                Text(itemId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
