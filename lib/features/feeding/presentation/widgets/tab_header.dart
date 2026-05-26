import 'package:flutter/material.dart';

class TabHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const TabHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

