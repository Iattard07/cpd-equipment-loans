import 'package:equipment_loan_v1_starter_app/json_functions/json_load_save.dart';
import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:material_ui/material_ui.dart';

var equipment = <String, String>{
  'ACM-01': 'Action Camera',
  'TRI-01': 'Travel tripod',
  'MIC-01': 'Shure microphone',
  'LPT-01': 'Dell Laptop',
  'AUD-01': 'Audio recorder',
  'GIM-01': 'Handheld gimbal',
};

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
  var largeCatalogue = true;

  int screen = 0;
  JSONLoadSave? jsonLoadSave;
  bool saving = false;
  List<Loan> loans = [];

  @override
  void initState() {
    super.initState();
    load();

    if (largeCatalogue) {
      equipment.addAll({
        for (var i = 1; i <= 200; i++) 'KIT-$i': 'Media kit $i',
      });
    }
  }

  Future<void> load() async {
    try {
      final openedJSON = await JSONLoadSave.open();
      final savedLoans = await openedJSON.read();
      if (!mounted) return;
      setState(() {
        jsonLoadSave = openedJSON;
        print(savedLoans);
        loans = savedLoans;
      });
    } catch (e) {
      print('Error saving loans: $e');

      if (!mounted) return;
      //setState(() => loadError = 'Could not open saved loans.');
    }
  }

  Future<void> save(List<Loan> updated) async {
    if (jsonLoadSave == null || saving) return;

    setState(() => saving = true);

    try {
      await jsonLoadSave!.write(updated);

      if (!mounted) return;

      setState(() {
        loans = updated;
      });

      print('Successfully saved ${loans.length} loans');
    } catch (e) {
      print('Error saving loans: $e');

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
    // if (saving || isOnLoan(itemId)) return;
    final borrowedDateTime = DateTime.now();
    final loan = Loan(
      itemId: itemId,
      borrowedDateTime: borrowedDateTime,
      dueDateTime: borrowedDateTime.add(const Duration(hours: 48)),
    );
    await save([...loans, loan]);
  }

  bool isOnLoan(String itemId) => loans.any((loan) => loan.itemId == itemId);

  Future<void> returnLoan(Loan loan) async {
    if (saving) return;
    await save(loans.where((entry) => entry.itemId != loan.itemId).toList());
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
              onPressed: saving || jsonLoadSave == null || isOnLoan(item.key)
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

  @override
  Widget build(BuildContext context) {
    final title = screen == 0 ? 'Catalogue' : 'Loans';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Switch(value: widget.darkMode, onChanged: widget.onChangeTheme),
        ],
      ),
      body: screen == 0 ? buildCatalogue() : buildLoans(),

      bottomNavigationBar: NavigationBar(
        selectedIndex: screen,
        onDestinationSelected: (value) => setState(() => screen = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Catalogue',
          ),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Loans'),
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
