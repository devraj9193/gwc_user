import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';

class DetailSection extends StatelessWidget {
  final String title;
  final Color? color;
  final List<Widget> children;

  const DetailSection({
    Key? key,
    required this.title,
    required this.children,
    this.color = gBlackColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 1.h),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: fontSize15,
              fontFamily: fontMedium,
              color: color,
            ),
          ),
          const Divider(color: gHintTextColor),
          SizedBox(height: 1.h),
          ...children,
        ],
      ),
    );
  }
}
