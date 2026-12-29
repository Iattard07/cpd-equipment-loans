import 'package:material_ui/material_ui.dart';

class UserForm extends StatefulWidget {
  final Map<String, String> users;
  final String? userId;
  final bool hasLoans;

  const UserForm({
    super.key,
    required this.users,
    this.userId,
    this.hasLoans = false,
  });

  @override
  State<UserForm> createState() {
    return _UserFormState();
  }
}

class _UserFormState extends State<UserForm> {
  final nameController = TextEditingController();
  final idController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      idController.text = widget.userId!;
      nameController.text = widget.users[widget.userId]!;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    super.dispose();
  }

  void saveUser() {
    final name = nameController.text.trim();
    final id = idController.text.trim().toUpperCase();

    if (name.isEmpty || id.isEmpty) {
      showMessage('Enter the name and user ID.');
      return;
    }
    if (widget.userId == null && widget.users.containsKey(id)) {
      showMessage('This user ID already exists.');
      return;
    }
    final updated = Map<String, String>.from(widget.users);
    updated[id] = name;
    Navigator.pop(context, updated);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void removeUser() {
    if (widget.hasLoans) {
      showMessage('Return this user’s equipment before removing them.');
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove user?'),
        content: Text('Remove ${widget.users[widget.userId]} from the list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final updated = Map<String, String>.from(widget.users);
              updated.remove(widget.userId);
              Navigator.pop(ctx);
              Navigator.pop(context, updated);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.userId != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit user' : 'Add user')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        children: [
          TextField(
            controller: nameController,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: idController,
            maxLength: 20,
            readOnly: editing,
            decoration: const InputDecoration(
              labelText: 'User ID',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: saveUser, child: const Text('Save user')),
          if (editing)
            TextButton(onPressed: removeUser, child: const Text('Remove user')),
        ],
      ),
    );
  }
}
