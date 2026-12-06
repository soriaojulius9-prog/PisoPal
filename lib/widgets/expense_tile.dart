import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/constants.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onDeleteTap;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.onTap,
    required this.onDelete,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(kCategoryIcons[expense.category] ?? Icons.category),
        ),
        title: Text(expense.name),
        subtitle: Text('${expense.category} • ${formatDate(expense.date)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatPeso(expense.amount),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (onDeleteTap != null)
              IconButton(
                tooltip: 'Delete expense',
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onDeleteTap,
              ),
          ],
        ),
      ),
    );
  }
}
