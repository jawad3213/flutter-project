import 'package:flutter/material.dart';

import '../../core/design_system/app_design_system.dart';

class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    super.key,
    required this.activeStep,
    this.stepCount = 3,
  });

  final int activeStep;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(stepCount, (int index) {
        final bool isActive = index == activeStep - 1;
        return Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.only(right: index == stepCount - 1 ? 0 : 8),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primary
                  : AppColors.outlineVariant.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
