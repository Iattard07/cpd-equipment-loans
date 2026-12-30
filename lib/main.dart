import 'package:equipment_loan_v1_starter_app/analytics.dart';
import 'package:equipment_loan_v1_starter_app/firebase_options.dart';
import 'package:equipment_loan_v1_starter_app/loan_storage.dart';
import 'package:equipment_loan_v1_starter_app/model/equipment.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:equipment_loan_v1_starter_app/reminders.dart';
import 'package:equipment_loan_v1_starter_app/widgets/catalogue_screen.dart';
import 'package:equipment_loan_v1_starter_app/widgets/desk_tile.dart';
import 'package:equipment_loan_v1_starter_app/widgets/loans_screen.dart';
import 'package:equipment_loan_v1_starter_app/widgets/users_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await setupReminders();
  } catch (e) {
    debugPrint('Could not start reminders: $e');
  }
  await setupAnalytics(DefaultFirebaseOptions.currentPlatform);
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
          seedColor: const Color(0xff006d65),
          brightness: darkMode ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: darkMode ? const Color(0xff72dfca) : const Color(0xff006d65),
          onPrimary: darkMode ? const Color(0xff063b35) : Colors.white,
          primaryContainer: darkMode
              ? const Color(0xff163f40)
              : const Color(0xffd7f3ed),
          surface: darkMode ? const Color(0xff0c1923) : const Color(0xfff1f6f9),
          surfaceContainerLow: darkMode
              ? const Color(0xff172a36)
              : Colors.white,
          onSurface: darkMode
              ? const Color(0xffedf6fb)
              : const Color(0xff152f42),
          onSurfaceVariant: darkMode
              ? const Color(0xffbfd1dc)
              : const Color(0xff486070),
          outlineVariant: darkMode
              ? const Color(0xff304854)
              : const Color(0xffd6e3ea),
        );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return MaterialApp(
      title: 'MCAST Equipment Loan Administration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colours,
        fontFamily: 'Calibri',
        fontFamilyFallback: const [
          'Carlito',
          'Segoe UI',
          'Arial',
          'sans-serif',
        ],
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 17),
          labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colours.outlineVariant),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: buttonShape,
            side: BorderSide(color: colours.primary),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colours.primary,
            foregroundColor: colours.onPrimary,
            shape: buttonShape,
            elevation: 0,
            minimumSize: const Size(0, 48),
          ),
        ),
        appBarTheme: AppBarThemeData(
          backgroundColor: darkMode
              ? const Color(0xff112d40)
              : const Color(0xff153955),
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

  Future<bool> save(List<Loan> updated) async {
    if (storage == null || saving) return false;
    setState(() => saving = true);
    try {
      await storage!.saveLoans(updated);
      if (!mounted) return true;
      setState(() {
        loans.clear();
        loans.addAll(updated);
      });
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the change. Try again.'),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<bool> borrow(Loan loan) async {
    if (!users.containsKey(loan.userId)) return false;
    if (loanProblem(loans, loan.itemId, loan.userId) != null) return false;
    final saved = await save([...loans, loan]);
    if (!saved) return false;
    await logLoanEvent('equipment_borrowed', loan.itemId);
    try {
      final message = await setReminder(loan, equipment[loan.itemId]!);
      if (message != null) showMessage(message);
    } catch (e) {
      showMessage('Loan saved. Could not schedule the reminder.');
    }
    return true;
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool isOnLoan(String itemId) => loans.any((loan) => loan.itemId == itemId);

  Future<bool> returnLoan(Loan loan) async {
    if (saving || !loans.contains(loan)) return false;
    final remaining = loans
        .where((entry) => entry.loanId != loan.loanId)
        .toList();
    final returned = await save(remaining);
    if (returned) {
      await logLoanEvent('equipment_returned', loan.itemId);
      try {
        await notifications.cancel(id: loan.reminderId);
      } catch (e) {
        showMessage('Item returned. Could not cancel its reminder.');
      }
      await removePhoto(loan.photoPath);
    }
    return returned;
  }

  void openScreen(Widget screen) {
    if (saving) return;
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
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
            Text(
              'MCAST Student House',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xffc7e4f2),
                letterSpacing: 0.4,
              ),
            ),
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
            onTap: () => openScreen(
              CatalogueScreen(
                equipment: equipment,
                users: users,
                loans: loans,
                onBorrow: borrow,
              ),
            ),
          ),
          DeskTile(
            title: 'Active loans',
            subtitle: loans.length == 1
                ? '1 item on loan'
                : '${loans.length} items on loan',
            icon: Icons.schedule,
            onTap: () => openScreen(
              LoansScreen(
                equipment: equipment,
                users: users,
                loans: loans,
                onReturn: returnLoan,
              ),
            ),
          ),
          DeskTile(
            title: 'Users',
            subtitle: users.length == 1
                ? '1 registered user'
                : '${users.length} registered users',
            icon: Icons.people,
            onTap: () => openScreen(
              UsersScreen(users: users, loans: loans, onSave: saveUsers),
            ),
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
}
