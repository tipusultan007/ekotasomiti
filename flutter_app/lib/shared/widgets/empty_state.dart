import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: context.palette.grey400),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(fontSize: 16, color: context.palette.grey600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
