import 'package:equipment_loan_v1_starter_app/widgets/users_screen.dart';
import 'package:equipment_loan_v1_starter_app/model/equipment.dart';
import 'package:equipment_loan_v1_starter_app/widgets/desk_tile.dart';
import 'package:equipment_loan_v1_starter_app/loan_storage.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() {
    return _MainAppState();
  }
}

class _MainAppState extends State<MainApp> {
  bool darkMode = false;

  void changeTheme(bool value) {
    setState(() {
      darkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colours =
        ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: darkMode ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: darkMode ? const Color(0xffcebaff) : const Color(0xff60419a),
          primaryContainer: darkMode
              ? const Color(0xff3b3054)
              : const Color(0xffece5ff),
          surface: darkMode ? const Color(0xff16131d) : const Color(0xfffaf8fe),
          surfaceContainerLow: darkMode
              ? const Color(0xff231f2b)
              : Colors.white,
        );

    return MaterialApp(
      title: 'MCAST Equipment Loan Administration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colours,
        appBarTheme: AppBarThemeData(
          backgroundColor: darkMode ? const Color(0xff352553) : colours.primary,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: LoanDesk(darkMode: darkMode, onChangeTheme: changeTheme),
    );
  }
}

class LoanDesk extends StatefulWidget {
  final bool darkMode;
  final void Function(bool value) onChangeTheme;

  const LoanDesk({
    super.key,
    required this.darkMode,
    required this.onChangeTheme,
  });

  @override
  State<LoanDesk> createState() {
    return _LoanDeskState();
  }
}

class _LoanDeskState extends State<LoanDesk> {
  //switch to generate 200 entries for profiling and testing
  final largeCatalogue = false;

  Map<String, String> equipment = {};
  LoanStorage? storage;
  bool saving = false;
  bool loadError = false;
  List<Loan> loans = [];
  Map<String, String> users = {};

  @override
  void initState() {
    super.initState();
    equipment = getEquipment(largeCatalogue);
    load();
  }

  Future<void> load() async {
    try {
      final database = await LoanStorage.open();
      final savedLoans = database.readLoans();
      final savedUsers = database.readUsers();
      if (!mounted) return;
      setState(() {
        storage = database;
        loans = savedLoans;
        users = savedUsers;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = true;
      });
    }
  }

  Future<void> saveUsers(Map<String, String> updated) async {
    if (storage == null || saving) return;
    setState(() => saving = true);
    try {
      await storage!.saveUsers(updated);
      if (!mounted) return;
      setState(() {
        users.clear();
        users.addAll(updated);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the users.')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> save(List<Loan> updated) async {
    if (storage == null || saving) return;

    setState(() => saving = true);

    try {
      await storage!.saveLoans(updated);

      if (!mounted) return;

      setState(() {
        loans.clear();
        loans.addAll(updated);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the change. Try again.')),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> borrow(String itemId) async {
    if (saving || isOnLoan(itemId)) return;
    final userId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select a user'),
        children: [
          if (users.isEmpty) const Text('Add a user first.'),
          for (final user in users.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, user.key),
              child: Text('${user.value} · ${user.key}'),
            ),
        ],
      ),
    );
    if (userId == null || !mounted) return;
    final problem = loanProblem(loans, itemId, userId);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    final borrowedDateTime = DateTime.now();
    final loan = Loan(
      userId: userId,
      itemId: itemId,
      borrowedDateTime: borrowedDateTime,
      dueDateTime: borrowedDateTime.add(const Duration(hours: 48)),
    );
    await save([...loans, loan]);
    if (mounted) Navigator.maybePop(context);
  }

  bool isOnLoan(String itemId) => loans.any((loan) => loan.itemId == itemId);

  Future<void> returnLoan(Loan loan) async {
    if (saving) return;
    await save(loans.where((entry) => entry.itemId != loan.itemId).toList());
    if (mounted) Navigator.maybePop(context);
  }

  Widget buildCatalogue() {
    // Convert the map entries to a list once before building
    final entries = equipment.entries.toList();

    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        var item = entries[index];
        return Card(
          child: ListTile(
            title: Text(item.value),

            subtitle: Text(
              '${item.key} · ${isOnLoan(item.key) ? 'On loan' : 'Available'}',
            ),

            trailing: TextButton(
              onPressed: saving || storage == null || isOnLoan(item.key)
                  ? null
                  : () => borrow(item.key),
              child: const Text('Borrow'),
            ),
          ),
        );
      },
    );
  }

  Widget buildLoans() {
    // Convert the map entries to a list once before building

    if (loans.isEmpty) return const Center(child: Text('No active loans'));
    return ListView.builder(
      itemCount: loans.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        var loan = loans[index];
        return Card(
          child: ListTile(
            title: Text(equipment[loan.itemId] ?? loan.itemId),
            subtitle: Text('Due ${formatDueTime(loan.dueDateTime)}'),
            trailing: TextButton(
              onPressed: saving ? null : () => returnLoan(loan),
              child: const Text('Return'),
            ),
          ),
        );
      },
    );
  }

  void openScreen(String title, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: screen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadError) {
      return const Scaffold(
        body: Center(child: Text('Could not open saved loans.')),
      );
    }
    if (storage == null) {
      return const Scaffold(body: Center(child: Text('Loading loans...')));
    }

    final available = equipment.keys.where((id) => !isOnLoan(id)).length;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 92,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MCAST Student House', style: TextStyle(fontSize: 16)),
            Text(
              'Equipment loans',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DeskTile(
            title: 'Catalogue',
            subtitle: '$available of ${equipment.length} items available',
            icon: Icons.inventory_2,
            onTap: () => openScreen('Catalogue', buildCatalogue()),
          ),
          DeskTile(
            title: 'Active loans',
            subtitle: loans.length == 1
                ? '1 item on loan'
                : '${loans.length} items on loan',
            icon: Icons.schedule,
            onTap: () => openScreen('Active loans', buildLoans()),
          ),
          DeskTile(
            title: 'Users',
            subtitle: users.length == 1
                ? '1 registered user'
                : '${users.length} registered users',
            icon: Icons.people,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UsersScreen(
                    users: users,
                    loans: loans,
                    onSave: saveUsers,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark mode'),
              value: widget.darkMode,
              onChanged: widget.onChangeTheme,
            ),
          ),
        ],
      ),
    );
  }

  String formatDueTime(DateTime dt) {
    final formats = MaterialLocalizations.of(context);
    final date = formats.formatMediumDate(dt);
    final time = formats.formatTimeOfDay(TimeOfDay.fromDateTime(dt));
    return '$date at $time';
  }
}
