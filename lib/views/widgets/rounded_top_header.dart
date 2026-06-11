import 'package:flutter/material.dart';

import '../../core/design_system/app_design_system.dart';

class RoundedTopHeader extends StatelessWidget {
  const RoundedTopHeader({
    super.key,
    required this.leading,
    required this.title,
    this.actions = const <Widget>[],
    this.bottom,
    this.backgroundColor = const Color(0xFF1A2E21),
    this.bottomPadding = AppSpacing.md,
    this.titleSpacing = 12,
    this.titleStyle,
    this.radius = 32,
  });

  final Widget leading;
  final String title;
  final List<Widget> actions;
  final Widget? bottom;
  final Color backgroundColor;
  final double bottomPadding;
  final double titleSpacing;
  final TextStyle? titleStyle;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(radius),
          bottomRight: Radius.circular(radius),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.sm,
            bottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  leading,
                  SizedBox(width: titleSpacing),
                  Expanded(
                    child: Text(
                      title,
                      style:
                          titleStyle ??
                          AppTextStyles.headline.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                    ),
                  ),
                  ...actions,
                ],
              ),
              if (bottom != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
