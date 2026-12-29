import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/widgets/item_heading.dart';
import 'package:material_ui/material_ui.dart';

class ItemDetails extends StatefulWidget {
  final String itemId;
  final int reminderId;
  final String name;
  final Map<String, String> users;
  final List<Loan> loans;
  final Future<bool> Function(Loan loan) onBorrow;

  const ItemDetails({
    super.key,
    required this.itemId,
    required this.reminderId,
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
  File? photo;

  void takePhoto() async {
    setState(() => saving = true);
    try {
      final level = await Battery().batteryLevel;
      if (!mounted) return;
      if (level < 15) {
        showMessage(
          'Camera unavailable below 15% battery. You can borrow without a photo.',
        );
        return;
      }
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
      if (!mounted || image == null) return;
      setState(() {
        photo = File(image.path);
      });
    } catch (e) {
      if (mounted) {
        showMessage(
          'Could not take a photo. Check the camera permission and battery.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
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
    File? savedPhoto;
    if (photo != null) {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final fileName = const Uuid().v4();
        savedPhoto = await photo!.copy('${directory.path}/$fileName.jpg');
      } catch (e) {
        if (!mounted) return;
        setState(() => saving = false);
        showMessage('Could not save the photo. Try again or remove it.');
        return;
      }
    }
    final now = DateTime.now();
    final loan = Loan(
      itemId: widget.itemId,
      photoPath: savedPhoto?.path,
      reminderId: widget.reminderId,
      userId: userId!,
      borrowedDateTime: now,
      dueDateTime: now.add(const Duration(hours: 48)),
    );
    final saved = await widget.onBorrow(loan);
    if (!saved && savedPhoto != null) {
      await removePhoto(savedPhoto.path);
    }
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
            const SizedBox(height: 28),
            const Text(
              'Condition photo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text('Optional'),
            const SizedBox(height: 12),
            if (photo != null) ...[
              Image.file(
                photo!,
                height: 170,
                semanticLabel: 'Equipment before the loan',
              ),
              TextButton(
                onPressed: saving ? null : () => setState(() => photo = null),
                child: const Text('Remove photo'),
              ),
            ],
            OutlinedButton(
              onPressed: saving ? null : takePhoto,
              child: Text(photo == null ? 'Take photo' : 'Retake photo'),
            ),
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
