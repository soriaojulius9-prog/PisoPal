import 'package:flutter/material.dart';

const List<String> kCategories = [
  'Food',
  'Transportation',
  'School Supplies',
  'Personal Needs',
];

const Map<String, IconData> kCategoryIcons = {
  'Food': Icons.restaurant,
  'Transportation': Icons.directions_bus,
  'School Supplies': Icons.menu_book,
  'Personal Needs': Icons.shopping_bag,
};

String formatPeso(double value) => '₱${value.toStringAsFixed(2)}';

String formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

/// Shows a red-accented confirmation dialog for destructive actions.
Future<bool> confirmDeleteDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}
