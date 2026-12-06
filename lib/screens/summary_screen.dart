import 'package:flutter/material.dart';

import '../services/expense_service.dart';
import '../utils/constants.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  void _editBudget(BuildContext context) {
    final ctrl = TextEditingController(
      text: expenseService.hasBudget
          ? expenseService.budget.toStringAsFixed(0)
          : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Budget'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Budget (₱)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim());
              if (v != null && v > 0) {
                expenseService.setBudget(v);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetBudget(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset budget?'),
        content: const Text(
          'This deletes your budget and ALL your expenses. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await expenseService.resetAll();
      messenger.showSnackBar(
        const SnackBar(content: Text('Budget and expenses deleted.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not reset: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: expenseService,
      builder: (context, _) {
        final hasBudget = expenseService.hasBudget;
        final budget = expenseService.budget;
        final spent = expenseService.totalSpent;
        final remaining = expenseService.remaining;
        final over = hasBudget && remaining < 0;
        final canReset = hasBudget || expenseService.expenses.isNotEmpty;
        final byCategory = expenseService.totalsByCategory;
        final progress = hasBudget && budget > 0
            ? (spent / budget).clamp(0.0, 1.0).toDouble()
            : 0.0;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Budget nimo'),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              onPressed: () => _editBudget(context),
                              icon: Icon(hasBudget ? Icons.edit : Icons.add),
                              label: Text(hasBudget ? 'Edit' : 'Set Budget'),
                            ),
                            if (canReset)
                              IconButton(
                                tooltip: 'Reset (delete budget and expenses)',
                                onPressed: () => _resetBudget(context),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (!hasBudget) ...[
                      const SizedBox(height: 8.0),
                      const Text(
                        'No budget set yet. Tap "Set Budget" to start.',
                      ),
                      if (spent > 0) ...[
                        const SizedBox(height: 8.0),
                        Text('Total Spent: ${formatPeso(spent)}'),
                      ],
                    ] else ...[
                      Text(
                        formatPeso(budget),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12.0),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10.0,
                        color: over ? Colors.red : Colors.green,
                      ),
                      const SizedBox(height: 12.0),
                      Text('Total Spent: ${formatPeso(spent)}'),
                      Text(
                        over
                            ? 'Over budget by ${formatPeso(-remaining)}'
                            : 'Remaining?: '
                                  '${formatPeso(remaining)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: over ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spending by Category',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8.0),
                    ...kCategories.map((c) {
                      final amt = byCategory[c] ?? 0.0;
                      final share = spent > 0 ? amt / spent : 0.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(kCategoryIcons[c], size: 20.0),
                                const SizedBox(width: 8.0),
                                Expanded(child: Text(c)),
                                Text(formatPeso(amt)),
                              ],
                            ),
                            const SizedBox(height: 4.0),
                            LinearProgressIndicator(value: share),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
