import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';

import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/constants.dart';

class OptionSelectionWidget extends StatefulWidget {
  final VoidCallback func;
  final String title;
  final bool isSelected;
  final double? buttonWidth;
  final Color? buttonColor;
  final Color? borderColor;
  final Color? textColor;
  const OptionSelectionWidget({
    Key? key,
    required this.func,
    required this.title,
    required this.isSelected,
    this.buttonWidth,
    this.buttonColor,
    this.borderColor,
    this.textColor,
  }) : super(key: key);

  @override
  State<OptionSelectionWidget> createState() => _OptionSelectionWidgetState();
}

class _OptionSelectionWidgetState extends State<OptionSelectionWidget> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
// Color buttonColor = widget.buttonColor ?? widget.isSelected
    //     ? gsecondaryColor.withOpacity(0.5)
    //     : gsecondaryColor.withOpacity(0.1);
    // return Padding(
    //   padding: EdgeInsets.symmetric(vertical: 1.5.h),
    //   child: ListTile(
    //     tileColor: widget.isSelected
    //         ? const Color(0xff365DF0)
    //         : const Color(0xffC2D1FC),
    //     shape: RoundedRectangleBorder(
    //       borderRadius: BorderRadius.circular(10),
    //       side: BorderSide(
    //         color: widget.isSelected
    //             ? const Color(0xff1C3985)
    //             : const Color(0xffC2D1FC),
    //         width: 2,
    //       ),
    //     ),
    //     title: Center(
    //       child: Text(
    //         widget.title,
    //         textAlign: TextAlign.center,
    //         style: TextStyle(
    //           fontFamily: widget.isSelected ? kFontMedium : kFontBook,
    //           color: widget.isSelected ? gWhiteColor : const Color(0xff365DF0),
    //           height: 1.5,
    //           fontSize: subHeadingFont,
    //         ),
    //       ),
    //     ),
    //     onTap: widget.func,
    //   ),
    // );

    // return Padding(
    //   padding: EdgeInsets.symmetric(vertical: 1.5.h,horizontal: 5.w),
    //   child: SizedBox(
    //     width: buttonWidth,
    //     child: TextButton(
    //       style: TextButton.styleFrom(
    //         backgroundColor:
    //         widget.isSelected ? const Color(0xff365DF0) : const Color(0xffC2D1FC),
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(50),
    //           side: BorderSide(
    //             color:
    //             widget.isSelected ? const Color(0xff1C3985) : const Color(0xffC2D1FC),
    //             width: 1,
    //           ),
    //         ),
    //         minimumSize: const Size(100, 50), // Set button size
    //       ),
    //       onPressed:widget.func,
    //       child: Text(
    //         widget.title,
    //         textAlign: TextAlign.center,
    //         style: TextStyle(
    //           fontFamily: widget.isSelected ? kFontMedium : kFontBook,
    //           color: widget.isSelected ? gWhiteColor : const Color(0xff365DF0),
    //           height: 1.5,
    //           fontSize: subHeadingFont,
    //         ),
    //       ),
    //     ),
    //   ),
    // );

    return GestureDetector(
      onTap: widget.func,
      child: Card(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.2),
        color: widget.isSelected
            ? widget.buttonColor ?? gsecondaryColor
            : gWhiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.15)),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.isDesktop ? 2.w : 4.w,
            vertical: responsive.isDesktop ? 1.2.h : 1.h,
          ),
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: widget.isSelected ? fontMedium : fontBook,
              fontSize: fontSize12,
              color: widget.isSelected ? gWhiteColor : const Color(0xFF344054),
            ),
          ),
        ),
      ),
    );

    // return GestureDetector(
    //   onTap: widget.func,
    //   child: Card(
    //     margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
    //     color: widget.buttonColor,
    //     elevation: 5,
    //     shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
    //     shape: RoundedRectangleBorder(
    //       borderRadius: BorderRadius.circular(12),
    //       side: BorderSide(
    //         color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
    //         width: 1,
    //       ),
    //     ),
    //     // decoration: BoxDecoration(
    //     //   color: widget.buttonColor,
    //     //   // color: widget.isSelected ? const Color(0xff365DF0) : const Color(0xffC2D1FC),
    //     //   borderRadius: BorderRadius.circular(8),
    //     //   boxShadow: widget.isSelected
    //     //       ? [
    //     //           BoxShadow(
    //     //             color: Colors.grey.withOpacity(0.5),
    //     //             blurRadius: 3,
    //     //             offset: const Offset(2, 3),
    //     //           ),
    //     //         ]
    //     //       : [],
    //     //   border: Border.all(
    //     //     color: widget.borderColor ?? gWhiteColor,width: 1.5,
    //     //         // ? gsecondaryColor
    //     //         // : gsecondaryColor.withOpacity(0.1),
    //     //     // widget.isSelected ? const Color(0xff1C3985) : const Color(0xffC2D1FC),
    //     //   ),
    //     // ),
    //     child: Padding(
    //       padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
    //       child: Center(
    //         child: Text(
    //           widget.title,
    //           textAlign: TextAlign.center,
    //           style: TextStyle(
    //             fontFamily: widget.isSelected ? kFontMedium : kFontBook,
    //             color: widget.textColor,
    //             // widget.isSelected ? gWhiteColor : gsecondaryColor,
    //             // color: widget.isSelected ? gWhiteColor : const Color(0xff365DF0),
    //             // height: 1.5,
    //             fontSize: subHeadingFont,
    //           ),
    //         ),
    //       ),
    //     ),
    //   ),
    // );
  }
}
