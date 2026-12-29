import 'dart:io';

import 'package:uuid/uuid.dart';

final _uuid = const Uuid();

class Loan {
  final String loanId;
  final String itemId;
  final String userId;
  final String? photoPath;
  final int reminderId;
  final DateTime borrowedDateTime;
  final DateTime dueDateTime;

  bool get overdue {
    return dueDateTime.isBefore(DateTime.now());
  }

  Loan.load({
    required this.loanId,
    required this.borrowedDateTime,
    required this.dueDateTime,
    required this.itemId,
    required this.userId,
    required this.reminderId,
    this.photoPath,
  });

  Loan({
    required this.borrowedDateTime,
    required this.dueDateTime,
    required this.itemId,
    required this.userId,
    required this.reminderId,
    this.photoPath,
  }) : loanId = _uuid.v4();

  factory Loan.fromJson(Map<String, dynamic> json, String directory) =>
      Loan.load(
        photoPath: json['photoName'] == null
            ? null
            : "$directory/${json['photoName']}",
        reminderId: json['reminderId'] as int,
        loanId: json['loanId'] as String,
        userId: json['userId'] as String,
        itemId: json['itemId'] as String,
        borrowedDateTime: DateTime.parse(json['borrowedDateTime'] as String),
        dueDateTime: DateTime.parse(json['dueDateTime'] as String),
      );

  Map<String, Object> toJson() => {
    'loanId': loanId,
    'reminderId': reminderId,
    if (photoPath != null) 'photoName': photoPath!.split('/').last,
    'itemId': itemId,
    'userId': userId,
    'borrowedDateTime': borrowedDateTime.toString(),
    'dueDateTime': dueDateTime.toString(),
  };
}

String? loanProblem(List<Loan> loans, String itemId, String userId) {
  if (loans.any((loan) => loan.itemId == itemId)) {
    return 'This item is already on loan.';
  }
  // An overdue loan still counts until the item is returned.
  if (loans.where((loan) => loan.userId == userId).length >= 2) {
    return 'This user has 2 active loans. Return an item first.';
  }
  return null;
}

Future<void> removePhoto(String? path) async {
  if (path == null) return;
  try {
    final photo = File(path);
    if (await photo.exists()) await photo.delete();
  } on FileSystemException {
    // The loan was already removed from Hive.
    return;
  }
}
