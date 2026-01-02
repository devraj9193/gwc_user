import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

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
    double buttonWidth = widget.buttonWidth ?? double.maxFinite;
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
      child: Container(
        alignment: Alignment.center, // Ensures content is centered
        width: buttonWidth, // Set fixed width
        padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
        margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
        decoration: BoxDecoration(
          color: widget.buttonColor,
          // color: widget.isSelected ? const Color(0xff365DF0) : const Color(0xffC2D1FC),
          borderRadius: BorderRadius.circular(30),
          boxShadow: widget.isSelected
              ? [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    blurRadius: 3,
                    offset: const Offset(2, 3),
                  ),
                ]
              : [],
          border: Border.all(
            color: widget.borderColor ?? gWhiteColor,width: 1.5,
                // ? gsecondaryColor
                // : gsecondaryColor.withOpacity(0.1),
            // widget.isSelected ? const Color(0xff1C3985) : const Color(0xffC2D1FC),
          ),
        ),
        child: Center(
          child: Text(
            widget.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: widget.isSelected ? kFontMedium : kFontBook,
              color: widget.textColor,
              // widget.isSelected ? gWhiteColor : gsecondaryColor,
              // color: widget.isSelected ? gWhiteColor : const Color(0xff365DF0),
              // height: 1.5,
              fontSize: subHeadingFont,
            ),
          ),
        ),
      ),
    );
  }
}
