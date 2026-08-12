import 'package:flutter/material.dart';

import '../../../model/combined_meal_model/new_healing_model.dart';

class HealingTab extends StatefulWidget {
  final NewHealingModel? healing;

  const HealingTab({Key? key, this.healing}) : super(key: key);

  @override
  State<HealingTab> createState() => _HealingTabState();
}

class _HealingTabState extends State<HealingTab> {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(child: Text("HEALING")),
      ],
    );
  }
}
