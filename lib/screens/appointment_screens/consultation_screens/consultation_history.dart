/*
we r getting value from new_list-stages screen
 */

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/button_widget.dart';
import '../../../model/dashboard_model/gut_model/gut_data_model.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/widgets.dart';
import 'package:intl/intl.dart';

import '../../gut_list_screens/new_stages_data.dart';

class ConsultationHistoryScreen extends StatefulWidget {
  final ConsultationHistory? consultationHistory;
  final StageType? stageType;
  const ConsultationHistoryScreen(
      {Key? key, this.consultationHistory, this.stageType})
      : super(key: key);

  @override
  State<ConsultationHistoryScreen> createState() => _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen> {
  String? consultationDateAndTime;

  getTime(String time) {
    var splited = time.split(':');
    print("splited:$splited");
    String hour = splited[0];
    String minute = splited[1];
    // int second = int.parse(splited[2]);
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    print("consultationHistory: ${widget.consultationHistory!.toJson()}");
    final conDate = DateTime.parse(widget.consultationHistory!.consultationDate!);
    final date = DateFormat('dd').format(conDate);
    final month = DateFormat('MMM yy').format(conDate);
    String formattedDate = getDayOfMonthSuffix(int.parse(date));
    print("$date$formattedDate $month");
    final formatedDateString = "$date$formattedDate $month";
    consultationDateAndTime =
        "$formatedDateString, ${getTime(widget.consultationHistory!.consultationStartTime!)} - ${getTime(widget.consultationHistory!.consultationEndTime!)}";

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 0.95),
      child: SafeArea(
        child: Scaffold(
          backgroundColor: gBackgroundColor,
          body: Column(
            children: [
              Expanded(
                child: buildUserDetails(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  buildUserDetails(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    print(MediaQuery.of(context).size.height);
    String? doctorName = "Dr.${widget.consultationHistory!.appointDoctor!.name}";
    String? designation =
        widget.consultationHistory!.appointDoctor!.doctor!.specialization!.name;
    // String? profilePic = consultationHistory!.appointDoctor!.profile;

    return LayoutBuilder(builder: (context, constraints) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 45.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
                image: DecorationImage(
                    image:
                        AssetImage("assets/images/consultation_completed.png"),
                    fit: BoxFit.scaleDown),
              ),
            ),
          ),
          Positioned(
            top: 40.h,
            left: 0,
            right: 0,
            child: Container(
              height: 66.h,
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              decoration: BoxDecoration(
                color: gWhiteColor,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 10.h),
                    // Text(
                    //   "Consultation History",
                    //   style: TextStyle(
                    //     color: gBlackColor,
                    //     fontFamily: kFontBold,
                    //     fontSize: 13.sp,
                    //   ),
                    // ),
                    // SizedBox(height: 6.h),
                    Text(
                      "About",
                      style: TextStyle(
                        color: gBlackColor,
                        fontFamily: kFontBold,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Center(
                      child: Text(
                        "${widget.consultationHistory?.appointDoctor?.doctor?.desc}",
                        // "${consultationHistory?.appointDoctor?.doctor?.experience}Yrs of Experience\t""${consultationHistory?.appointDoctor?.doctor?.desc}" ?? '',
                        style: TextStyle(
                            color: gBlackColor,
                            fontFamily: kFontBook,
                            fontSize: 10.sp,
                            height: 1.5),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      (widget.stageType != null && widget.stageType == StageType.analysis)
                          ? "Your Last Consultation Date & Time"
                          : "Consultation Date & Time",
                      style: TextStyle(
                          color: gBlackColor,
                          fontFamily: kFontBold,
                          fontSize: 12.sp,
                          height: 1.5),
                    ),
                    SizedBox(height: 1.5.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          "assets/images/new_ds/history_timer.png",
                          width: 15.sp,
                          height: 15.sp,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          consultationDateAndTime ?? '',
                          style: TextStyle(
                              color: gBlackColor,
                              fontFamily: kFontBook,
                              fontSize: 10.sp,
                              height: 1.5),
                        )
                      ],
                    ),
                    (height <= 600)
                        ? SizedBox(height: 5.h)
                        : (height > 600 && height < 800)
                            ? SizedBox(height: 12.h)
                            : SizedBox(height: 14.h),
                    Center(
                      child: Text(
                        (widget.stageType != null && widget.stageType == StageType.analysis)
                            ? consultationStage3SubText
                            : "Your doctor is analysing your case. Check back in a few hours for an update.",
                        style: TextStyle(
                            color: gBlackColor,
                            fontFamily: kFontBook,
                            fontSize: 10.sp,
                            height: 1.6),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Center(
                      child: ButtonWidget(
                        text: 'Close',
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        isLoading: false,
                        color: kNumberCircleRed,
                        radius: 8,buttonWidth: 20.w,
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          // center card widget
          Positioned(
            top: 36.h,
            left: 20.w,
            right: 20.w,
            child: Container(
              // width: double.maxFinite,
              height: 8.h,
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: gSitBackBgColor,
                boxShadow: [
                  BoxShadow(
                    color: kLineColor.withOpacity(0.5),
                    offset: const Offset(2, 5),
                    blurRadius: 5,
                  )
                ],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    doctorName,
                    style: TextStyle(
                      color: gBlackColor,
                      fontFamily: kFontBold,
                      fontSize: 12.dp,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    designation ?? '',
                    style: TextStyle(
                      color: gTextColor,
                      height: 1.3,
                      fontFamily: kFontBook,
                      fontSize: 10.dp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget showNameWidget() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(8, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Image(
            image: const AssetImage("assets/images/Group 3776.png"),
            height: 8.h,
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Text(
              "My Evaluation",
              style: TextStyle(
                  fontFamily: kFontMedium, color: gTextColor, fontSize: 12.sp),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_sharp,
            color: gMainColor,
            size: 2.h,
          )
        ],
      ),
    );
  }
}
