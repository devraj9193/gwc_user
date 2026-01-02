import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../widgets/constants.dart';

class LabelTextField extends StatelessWidget {
  final String name;
  final double? fontSize;
  final double textScaleFactor;
  final bool isRequired;
  final TextAlign textAlign;
  final Color? textColor;
  final FontWeight? fontWeight;
  final bool isStart;

  const LabelTextField({
    Key? key,
    required this.name,
    this.fontSize,
    this.textScaleFactor = 0.9,
    this.isRequired = true,
    this.textAlign = TextAlign.start,
    this.textColor,
    this.fontWeight,
    this.isStart = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: isStart ? 0 : 2.h,bottom: 0.h),
      child: RichText(
        textAlign: textAlign,
        text: TextSpan(
          text: name,
          style: TextStyle(
            fontSize: fontSize ?? questionFont,
            color: textColor ?? gBlackColor,
            height: 1.35,
            fontFamily: kFontMedium,
            fontWeight: fontWeight,
          ),
          children: isRequired
              ? [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      fontSize: fontSize ?? questionFont,
                      color: kPrimaryColor,
                      fontFamily: "PoppinsSemiBold",
                    ),
                  ),
                ]
              : [],
        ),
        textScaler: TextScaler.linear(textScaleFactor),
      ),
    );
  }
}
