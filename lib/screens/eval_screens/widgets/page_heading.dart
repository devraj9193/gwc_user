import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../widgets/constants.dart';

class PageHeading extends StatefulWidget {
  final String heading;
  const PageHeading({Key? key, required this.heading, }) : super(key: key);

  @override
  State<PageHeading> createState() => _PageHeadingState();
}

class _PageHeadingState extends State<PageHeading> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: Text(
        widget.heading,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: kFontBold,
          color: gBlackColor,
          fontSize: fontSize20,
        ),
      ),
    );
  }
}
