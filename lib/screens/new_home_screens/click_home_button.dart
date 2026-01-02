import 'package:flutter/material.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'new_home_screens.dart';

class ClickHomwButton extends StatefulWidget {
  const ClickHomwButton({
    Key? key,
  }) : super(key: key);

  @override
  State<ClickHomwButton> createState() => _ClickHomwButtonState();
}

class _ClickHomwButtonState extends State<ClickHomwButton> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GestureDetector(
          onTap: (){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const NewHomeScreens();
                },
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 1.5.h,horizontal: 5.w),
            decoration: BoxDecoration(
              color: gGreyColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text("Home Screen", textAlign: TextAlign.start,
              style: TextStyle(
                color: eUser().mainHeadingColor,
                fontFamily: eUser().mainHeadingFont,
                fontSize: eUser().buttonTextSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
