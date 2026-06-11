import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/app_design_system.dart';

class AppMenuButton extends StatelessWidget {
  const AppMenuButton({
    super.key,
    required this.onPressed,
    this.color = Colors.white,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8.0),
      decoration: const BoxDecoration(
        color: Color(0xFF232F1A),
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        splashRadius: 22,
        icon: Icon(Icons.menu_rounded, color: color, size: 24),
      ),
    );
  }
}

class AppBackIconButton extends StatelessWidget {
  const AppBackIconButton({
    super.key,
    required this.onPressed,
    this.color = Colors.white,
  });

  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8.0),
      decoration: const BoxDecoration(
        color: Color(0xFF232F1A),
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        splashRadius: 22,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        icon: Icon(Icons.chevron_left_rounded, color: color, size: 28),
      ),
    );
  }
}
