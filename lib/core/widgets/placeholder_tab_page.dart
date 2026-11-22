import 'package:flutter/material.dart';
import 'package:lingo_leap/core/widgets/empty_view.dart';

class PlaceholderTabPage extends StatelessWidget {
  const PlaceholderTabPage({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: EmptyView(icon: icon, title: title, message: message),
    );
  }
}
