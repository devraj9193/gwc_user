import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../constants.dart';

class LabelWidget extends StatelessWidget {
  final String text;
  final bool isRequired;
  final Color clr;
  final Widget child;
  final double? size;
  final String? font;

  /// 🔥 NEW
  final bool isRow; // row or column layout
  final bool isAlignCenter;
  final Key? questionsKey;
  const LabelWidget({
    Key? key,
    required this.text,
    this.isRequired = false,
    this.clr = gHintTextColor,
    required this.child,
    this.size,
    this.isRow = false,
    this.isAlignCenter = false,this.font = fontMedium, this.questionsKey,
  }) : super(key: key);

  Widget _label() {
    return RichText(
      textAlign: isAlignCenter ? TextAlign.center: TextAlign.start,
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: clr,
          fontFamily: font,
          fontSize: size ?? fontSize12,
        ),
        children: isRequired
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: gsecondaryColor),
                )
              ]
            : [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    /// ================= COLUMN MODE (DEFAULT) =================
    if (!isRow) {
      return Container(
        key: questionsKey,
        child: Column(
          crossAxisAlignment: isAlignCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            _label(),
            SizedBox(height: 1.h),
            child,
          ],
        ),
      );
    }

    /// ================= ROW MODE =================
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _label(),
        Expanded(child: child),
      ],
    );
  }
}
