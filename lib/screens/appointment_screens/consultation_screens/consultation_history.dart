/*
we r getting value from new_list-stages screen
 */

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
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
  State<ConsultationHistoryScreen> createState() =>
      _ConsultationHistoryScreenState();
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
    final responsive = ResponsiveHelper(context);
    print("consultationHistory: ${widget.consultationHistory!.toJson()}");
    final conDate =
        DateTime.parse(widget.consultationHistory!.consultationDate!);
    final date = DateFormat('dd').format(conDate);
    final month = DateFormat('MMM yy').format(conDate);
    String formattedDate = getDayOfMonthSuffix(int.parse(date));
    print("$date$formattedDate $month");
    final formatedDateString = "$date$formattedDate $month";
    consultationDateAndTime =
        "$formatedDateString, ${getTime(widget.consultationHistory!.consultationStartTime!)} - ${getTime(widget.consultationHistory!.consultationEndTime!)}";

    String? doctorName =
        "Dr.${widget.consultationHistory!.appointDoctor!.name}";
    String? designation =
        "${widget.consultationHistory!.appointDoctor!.doctor!.specialization!.name}";

    return Scaffold(
      backgroundColor: gBgColor,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: responsive.isDesktop ? 400 : double.maxFinite,
                  padding: const EdgeInsets.all(20),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 35.h,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Image(
                            image: AssetImage(
                                "assets/images/consultation_completed.png"),
                            fit: BoxFit.scaleDown,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        Text(
                          doctorName,
                          style: TextStyle(
                            fontSize: fontSize20,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          designation,
                          style: TextStyle(
                            fontSize: fontSize12,
                            color: Colors.blueGrey,
                            letterSpacing: 1,
                            fontFamily: fontMedium,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "${widget.consultationHistory?.appointDoctor?.doctor?.desc}",
                            style: TextStyle(
                              fontSize: fontSize12,
                              fontFamily: fontBook,
                              color: gBlackColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        // Text(
                        //   (widget.stageType != null &&
                        //       widget.stageType == StageType.analysis)
                        //       ? "Your Last Consultation Date & Time"
                        //       : "Consultation Date & Time",
                        //   style: TextStyle(
                        //       color: gBlackColor,
                        //       fontFamily: kFontBold,
                        //       fontSize: 12.sp,
                        //       height: 1.5),
                        // ),
                        // SizedBox(height: 1.5.h),
                        Row(
                          children: [
                            Expanded(
                              child: infoCard(
                                icon: Icons.calendar_today,
                                title: "DATE",
                                value: formatedDateString,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: infoCard(
                                icon: Icons.access_time,
                                title: "TIME",
                                value:
                                    "${getTime(widget.consultationHistory!.consultationStartTime!)} - ${getTime(widget.consultationHistory!.consultationEndTime!)}",
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F0F7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// TITLE
                              Row(
                                children: [
                                  Icon(
                                    Icons.more_horiz,
                                    size: 2.h,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(width: 0.5.w),
                                  Text(
                                    "Status Update",
                                    style: TextStyle(
                                      fontFamily: fontMedium,
                                      fontSize: fontSize12,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    color: gHintTextColor,
                                    fontSize: fontSize12,
                                    fontFamily: fontMedium,
                                  ),
                                  children: [
                                    const TextSpan(text: "Your doctor is "),
                                    TextSpan(
                                      text: "analysing your case",
                                      style: TextStyle(
                                        fontFamily: fontMedium,
                                        color: Colors.blue,
                                        fontSize: fontSize12,
                                      ),
                                    ),
                                    const TextSpan(
                                        text:
                                            ". Check back in a few hours for an update."),
                                  ],
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 2.h,
                                      color: Colors.blue,
                                    ),
                                    SizedBox(width: 0.5.w),
                                    Expanded(
                                      child: Text(
                                        "All summaries are securely stored in your Health Vault.",
                                        style: TextStyle(
                                          fontSize: fontSize11,
                                          fontFamily: fontBook,
                                          color: gHintTextColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text("Dismiss Summary"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black87,
                  padding:
                      EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// INFO CARD WIDGET
  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              Text(
                value,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class ConsultationHistorys extends StatefulWidget {
  final ConsultationHistory? consultationHistory;
  final StageType? stageType;
  const ConsultationHistorys(
      {Key? key, this.consultationHistory, this.stageType})
      : super(key: key);

  @override
  State<ConsultationHistorys> createState() => _ConsultationHistorysState();
}

class _ConsultationHistorysState extends State<ConsultationHistorys> {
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
    final conDate =
        DateTime.parse(widget.consultationHistory!.consultationDate!);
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
    String? doctorName =
        "Dr.${widget.consultationHistory!.appointDoctor!.name}";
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
                      (widget.stageType != null &&
                              widget.stageType == StageType.analysis)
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
                        (widget.stageType != null &&
                                widget.stageType == StageType.analysis)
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
                        radius: 8,
                        // buttonWidth: 20.w,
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
