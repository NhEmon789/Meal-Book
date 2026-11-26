import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/widgets/month_selector.dart';
import '../../core/widgets/profile_button.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPalette.seed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: MonthSelector(),
            ),
          ),
          const ProfileButton(),
        ],
      ),
    );
  }
}
