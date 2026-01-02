import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../widgets/constants.dart';

class CustomGroupDivider extends StatelessWidget {
  final bool isLastInGroup;
  final double height;

  const CustomGroupDivider({
    Key? key,
    this.isLastInGroup = false,
    this.height = 5.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height.h,
      color: isLastInGroup
          ? gsecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.8))
          : gBlackColor.withAlpha(80),
    );
  }
}
