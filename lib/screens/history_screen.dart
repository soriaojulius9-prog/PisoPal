import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../services/expense_service.dart';
import '../utils/constants.dart';
import '../widgets/expense_tile.dart';
import 'expense_form_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _deleteOne(BuildContext context, Expense expense) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDeleteDialog(
      context,
      title: 'Delete expense?',
      message:
          'Remove "${expense.name}" (${formatPeso(expense.amount)})? '
          'This will also subtract it from your total spent.',
    );
    if (!ok) return;
    try {
      await expenseService.deleteExpense(expense.id);
      messenger.showSnackBar(
        SnackBar(content: Text('Deleted "${expense.name}".')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not delete: $e')));
    }
  }

  Future<void> _clearAll(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDeleteDialog(
      context,
      title: 'Clear all history?',
      message:
          'This deletes all your expense history and resets your total spent '
          'to ₱0.00. Your budget will be kept.',
      confirmLabel: 'Clear all',
    );
    if (!ok) return;
    try {
      await expenseService.clearHistory();
      messenger.showSnackBar(
        const SnackBar(content: Text('History cleared and total spent reset.')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not clear history: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: expenseService,
      builder: (context, _) {
        final items = expenseService.expenses;
        if (items.isEmpty) {
          return const Center(
            child: Text('No expenses yet. Tap + to add one.'),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 4.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${items.length} ${items.length == 1 ? 'item' : 'items'}'
                      ' • Spent: ${formatPeso(expenseService.totalSpent)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _clearAll(context),
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'Clear all',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final e = items[i];
                  return ExpenseTile(
                    expense: e,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExpenseFormScreen(expense: e),
                      ),
                    ),
                    onDelete: () => expenseService.deleteExpense(e.id),
                    onDeleteTap: () => _deleteOne(context, e),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
