import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final Color? color;
  const SectionHeader({
    Key? key,
    required this.title,
    this.color = gBlackColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 1.5.h),
        Text(
          title,
          style: TextStyle(
            fontSize: fontSize18,
            fontFamily: fontMedium,
            color: color,
          ),
        ),
        const Divider(color: kLineColor, thickness: 1),
      ],
    );
  }
}
