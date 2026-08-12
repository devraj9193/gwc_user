import 'package:flutter/material.dart';

import '../../../model/combined_meal_model/new_nourish_model.dart';

class NourishTab extends StatefulWidget {
  final NewNourishModel? nourish;
  const NourishTab({Key? key, this.nourish}) : super(key: key);

  @override
  State<NourishTab> createState() => _NourishTabState();
}

class _NourishTabState extends State<NourishTab> {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(child: Text("NOURISH")),
      ],
    );
  }
}
