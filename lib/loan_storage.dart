import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

class LoanStorage {
  final Box box;

  LoanStorage(this.box);

  static Future<LoanStorage> open() async {
    final directory = await getApplicationDocumentsDirectory();
    Hive.init(directory.path);
    final box = await Hive.openBox('equipment');
    return LoanStorage(box);
  }

  List<Loan> readLoans() {
    final List saved = box.get('loans', defaultValue: []);
    return saved.map((entry) {
      return Loan.fromJson(Map<String, dynamic>.from(entry));
    }).toList();
  }

  Future<void> saveLoans(List<Loan> loans) async {
    final entries = loans.map((loan) => loan.toJson()).toList();
    await box.put('loans', entries);
  }

  Map<String, String> readUsers() {
    return Map<String, String>.from(box.get('users', defaultValue: {}));
  }

  Future<void> saveUsers(Map<String, String> users) async {
    await box.put('users', users);
  }
}
