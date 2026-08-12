import 'package:flutter/material.dart';

import '../../../model/combined_meal_model/new_prep_model.dart';

class PrepTab extends StatefulWidget {
  final NewPrepModel? prep;

  const PrepTab({Key? key, this.prep}) : super(key: key);

  @override
  State<PrepTab> createState() => _PrepTabState();
}

class _PrepTabState extends State<PrepTab> {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(child: Text("PREP")),
      ],
    );
  }
}
