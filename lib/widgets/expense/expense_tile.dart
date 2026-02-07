import 'package:flutter/material.dart';

class ExpenseTile extends StatelessWidget {
  final String title;
  final String amount;
  final String date;
  final String category;
  final IconData categoryIcon;
  final VoidCallback onTap;

  const ExpenseTile({
    super.key,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.categoryIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          categoryIcon,
          color: Theme.of(context).primaryColor,
        ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        '$category • $date',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Text(
        amount,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
      ),
      onTap: onTap,
    );
  }
}