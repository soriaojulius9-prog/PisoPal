import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<Expense> _expenses = [];
  double? _budget; // null means no budget is set
  String? _uid;
  StreamSubscription? _expSub;
  StreamSubscription? _budgetSub;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  bool get hasBudget => _budget != null;
  double get budget => _budget ?? 0.0;
  double get totalSpent => _expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get remaining => budget - totalSpent;

  Map<String, double> get totalsByCategory {
    final map = <String, double>{};
    for (final e in _expenses) {
      map[e.category] = (map[e.category] ?? 0.0) + e.amount;
    }
    return map;
  }

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> get _col =>
      _userDoc.collection('expenses');

  void start(String uid) {
    if (_uid == uid) return;
    stop();
    _uid = uid;
    _expSub = _col.snapshots().listen((snap) {
      _expenses
        ..clear()
        ..addAll(snap.docs.map((d) => _fromMap(d.id, d.data())));
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    });
    _budgetSub = _userDoc.snapshots().listen((doc) {
      final value = doc.data()?['budget'];
      _budget = value is num ? value.toDouble() : null;
      notifyListeners();
    });
  }

  void stop() {
    _expSub?.cancel();
    _budgetSub?.cancel();
    _expSub = null;
    _budgetSub = null;
    _uid = null;
    _expenses.clear();
    _budget = null;
  }

  Future<void> _deleteAllExpenses() async {
    if (_uid == null) return;
    final snap = await _col.get();
    final docs = snap.docs;
    for (var i = 0; i < docs.length; i += 400) {
      final batch = _db.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }

  // Deletes only the expense history; keeps the user's budget.
  Future<void> clearHistory() => _deleteAllExpenses();

  Future<void> setBudget(double value) =>
      _userDoc.set({'budget': value}, SetOptions(merge: true));

  // Deletes the budget and every expense of this user.
  Future<void> resetAll() async {
    if (_uid == null) return;
    await _deleteAllExpenses();
    await _userDoc.set({
      'budget': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> addExpense(Expense e) => _col.doc(e.id).set(_toMap(e));

  Future<void> updateExpense(Expense e) => _col.doc(e.id).set(_toMap(e));

  Future<void> deleteExpense(String id) => _col.doc(id).delete();

  Map<String, dynamic> _toMap(Expense e) => {
    'name': e.name,
    'amount': e.amount,
    'category': e.category,
    'date': Timestamp.fromDate(e.date),
  };

  Expense _fromMap(String id, Map<String, dynamic> m) {
    final amount = m['amount'];
    final date = m['date'];
    return Expense(
      id: id,
      name: (m['name'] as String?) ?? '',
      amount: amount is num ? amount.toDouble() : 0.0,
      category: (m['category'] as String?) ?? 'Personal Needs',
      date: date is Timestamp ? date.toDate() : DateTime.now(),
    );
  }
}

final ExpenseService expenseService = ExpenseService();
