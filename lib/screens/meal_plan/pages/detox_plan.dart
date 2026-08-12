import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:gwc_customer_web/model/program_model/program_days_model/child_program_day.dart';
import 'package:gwc_customer_web/screens/combined_meal_plan/tracker_widgets/new_tracker_screen.dart';
import 'package:gwc_customer_web/screens/combined_meal_plan/widgets/thumbnail_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;

import '../../../model/combined_meal_model/detox_nourish_model/child_detox_model.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/combined_meal_model/new_detox_model.dart';
import '../../../model/error_model.dart';
import '../../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../services/program_service/program_service.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import '../../../widgets/unfocus_widget.dart';
import '../../../widgets/widgets.dart';
import '../../combined_meal_plan/day_tracker.dart';
import '../../combined_meal_plan/meal_plan_portrait_video.dart';
import '../../dashboard_screen.dart';
import '../../prepratory plan/new/meal_plan_recipe_details.dart';

class DetoxPlan extends StatefulWidget {
  /// this one not using
  final String? transStage;

  /// both receipeVideoLink,trackerVideoLink are used for showing video
  ///
  final String? receipeVideoLink;
  final String? trackerVideoLink;

  /// used when we came from start program screen
  final bool viewDay1Details;

  /// from this we are making events touch to ignore
  /// when came from start screen or for upcoming stages
  final bool showBlur;

  /// from this variable we r showing clap sheet
  /// when it becomes true
  final bool isHealingStarted;
  final ValueSetter<bool>? onChanged;
  final NewDetoxModel? detoxModel;
  final String mealNote;

  const DetoxPlan({
    Key? key,
    this.transStage,
    this.receipeVideoLink,
    this.trackerVideoLink,
    this.viewDay1Details = false,
    this.showBlur = false,
    this.isHealingStarted = false,
    this.onChanged,
    this.detoxModel,
    required this.mealNote,
  }) : super(key: key);

  @override
  State<DetoxPlan> createState() => _DetoxPlanState();
}

class _DetoxPlanState extends State<DetoxPlan> {
  int planStatus = 0;
  String headerText = "";
  Color textColor = gWhiteColor;

  Map<String, List<ChildMealPlanDetailsModel1>> mealPlanData1 = {};

  int? nextDay;
  int? presentDay;
  int? selectedDay;
  bool? isDayCompleted;
  bool isTrackerSubmitted = false;
  List<ChildProgramDayModel> listData = [];

  bool isLoading = false;

  ChildDetoxModel? _childDetoxModel;
  bool isDetoxCompleted = false;

  int? totalDays;

  @override
  void initState() {
    super.initState();
    getProgramData(widget.detoxModel, widget.mealNote);
  }

  getProgramData(NewDetoxModel? detoxModel, String mealNote) async {
    setState(() {
      showShimmer = true;
    });

    if (detoxModel != null) {
      _childDetoxModel = detoxModel.value;

      if (mealNote == "null" || mealNote == "") {
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            showMoreBenefitsTextSheet(mealNote, isMealNote: true);
          });
        });
      }

      if (detoxModel.totalDays != null) {
        totalDays = detoxModel.totalDays ?? 5;
      }
    }

    detoxModel!.value!.details!.forEach((key, value) {
      value.data!.forEach((k, v1) {});
    });

    storeDetails();
    setState(() {
      showShimmer = false;
    });
  }

  storeDetails() {
    presentDay = int.tryParse(_childDetoxModel!.currentDay!) ?? 1;
    nextDay = presentDay! + 1;
    selectedDay = presentDay;

    listData.clear();

    _childDetoxModel!.details!.forEach((key, value) {
      DetoxHealingModel _model = value;
      listData.add(
        ChildProgramDayModel(
          dayNumber: _model.programDay,
          isCompleted: (_model.isDayCompleted != "")
              ? int.parse(_model.isDayCompleted!)
              : 0,
          isTrackerSubmitted: (_model.isTrackerSubmitted != "")
              ? int.parse(_model.isTrackerSubmitted!)
              : 0,
        ),
      );
    });

    // set current day flags
    for (var element in listData) {
      if (int.parse(element.dayNumber!) == selectedDay) {
        isDayCompleted = element.isCompleted == 1;
        isTrackerSubmitted = element.isTrackerSubmitted == 1;
      }
    }

    getMealFromDay(presentDay!);

    // CHECK FOR PREVIOUS UNFILLED DAY
    for (int i = 0; i < presentDay!; i++) {
      if (listData[i].isTrackerSubmitted == 0 && (i + 1) != selectedDay!) {
        String missingDay = listData[i].dayNumber!;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          showMoreTextSheet(missingDay, previousDay: true);
        });

        break;
      }
    }
  }

  void updateFlagsForDay(int day) {
    final data = listData.firstWhere(
          (e) => int.parse(e.dayNumber!) == day,
      orElse: () => listData.first,
    );

    setState(() {
      isDayCompleted = data.isCompleted == 1;
      isTrackerSubmitted = data.isTrackerSubmitted == 1;
    });
  }

  /// this will be showing when user not submitted previous day data and tracker
  showMoreTextSheet(String? dayNumber, {bool previousDay = false}) {
    return AppConfig().showSheet(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Column(
                children: [
                  Text(
                    "It is key to complete your Previous day tracker before moving on to the Current day.",
                    style: TextStyle(
                        fontSize: subHeadingFont,
                        fontFamily: kFontBook,
                        height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.h),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);

                      selectedDay = int.parse(dayNumber!);

                      // update the flags
                      updateFlagsForDay(int.parse(dayNumber));

                      Future.delayed(const Duration(milliseconds: 200), () {
                        getMealFromDay(selectedDay!);
                        setState(() {});
                      });
                    },
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 1.h, horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: gsecondaryColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: gMainColor, width: 1),
                        ),
                        child: Text(
                          previousDay
                              ? 'Fill Day $dayNumber'
                              : 'Go to - Day $dayNumber',
                          style: TextStyle(
                            fontFamily: kFontMedium,
                            color: gWhiteColor,
                            fontSize: 13.dp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 1.h)
        ],
      ),
      bottomSheetHeight: 40.h,
      circleIcon: bsHeadPinIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: SafeArea(
        child: Center(
          child: SizedBox(
            width: responsive.isMobile
                ? double.infinity
                : MediaQuery.of(context).size.width * 0.5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.only(top: 2.h, left: 2.w),
                  height: 6.h,
                  child: ListView.builder(
                    itemCount: listData.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (BuildContext context, int index) {
                      return dayItems(index);
                    },
                  ),
                ),
                Expanded(
                  child: isLoading
                      ? Center(child: buildCircularIndicator())
                      : mealPlanData1.isNotEmpty
                          ? UnfocusWidget(
                              child: SizedBox(
                                child: SingleChildScrollView(
                                  child: (showShimmer)
                                      ? IgnorePointer(
                                          child: Shimmer.fromColors(
                                          baseColor:
                                              Colors.grey.withOpacity(0.3),
                                          highlightColor:
                                              Colors.grey.withOpacity(0.7),
                                          child: mainView(),
                                          period:
                                              const Duration(microseconds: 0),
                                        ))
                                      : mainView(),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool showShimmer = false;

  /// this is used to get all the days
  /// we r showing days from the list not from the total_days
  dayItems(int index) {
    return GestureDetector(
      onTap: (widget.viewDay1Details)
          ? () {
        // View-only mode
        setState(() {
          showShimmer = true;
          selectedDay = int.parse(listData[index].dayNumber!);
        });
        updateFlagsForDay(selectedDay!);
        getMealFromDay(selectedDay!);
      }
          : checkOnTapCondition(index, listData)
          ? () {
        int tappedDay = int.parse(listData[index].dayNumber!);
        selectedDay = tappedDay;

        setState(() {
          showShimmer = true;
        });

        // 🔥 Check if any previous day tracker is missing
        bool missingFound = false;
        for (int i = 0; i < presentDay! - 1; i++) {
          if (listData[i].isTrackerSubmitted == 0 &&
              listData[index].dayNumber != listData[i].dayNumber) {
            missingFound = true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showMoreTextSheet(listData[i].dayNumber);
            });
            break;
          }
        }

        if (!missingFound) {
          // 🔥 Update UI flags (Completed / Submitted)
          updateFlagsForDay(tappedDay);

          print("isDayCompleted: $isDayCompleted");
          print("isTrackerSubmitted: $isTrackerSubmitted");

          getMealFromDay(tappedDay);
        }
      }
          : () {
        print("Disabled");
      },
      child: Opacity(
        opacity: widget.viewDay1Details ? 1.0 : getOpacity(index, listData),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: MealPlanConstants().dayBorderColor,
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(15),
            ),
            color: (listData[index].dayNumber == selectedDay.toString())
                ? kNumberCircleAmber
                : (listData[index].isCompleted == 1)
                ? MealPlanConstants().dayBgSelectedColor
                : (listData[index].dayNumber == presentDay.toString())
                ? MealPlanConstants().dayBgPresentdayColor
                : MealPlanConstants().dayBgNormalColor,
          ),
          margin: EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
          child: Center(
            child: Text(
              'DAY ${listData[index].dayNumber!}',
              style: TextStyle(
                fontSize: (listData[index].dayNumber == presentDay.toString() ||
                    listData[index].dayNumber == nextDay.toString())
                    ? MealPlanConstants().presentDayTextSize
                    : MealPlanConstants().DisableDayTextSize,
                fontFamily:
                (listData[index].dayNumber == presentDay.toString() ||
                    listData[index].dayNumber == nextDay.toString())
                    ? MealPlanConstants().dayTextFontFamily
                    : MealPlanConstants().dayUnSelectedTextFontFamily,
                color: (listData[index].isCompleted == 1 ||
                    listData[index].dayNumber == presentDay.toString())
                    ? MealPlanConstants().dayTextSelectedColor
                    : MealPlanConstants().dayTextColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List lst = [];

  getMealFromDay(int day) {
    _childDetoxModel!.details!.forEach((key, value) {
      DetoxHealingModel _model = value;
      if (key == day.toString()) {
        mealPlanData1 = _model.data!;
      }
    });

    for (var element in mealPlanData1.values) {
      for (var item in element) {
        lst.add(item);
      }
    }

    setState(() {
      showShimmer = false;
    });
  }

  checkOnTapCondition(int index, List<ChildProgramDayModel> listData) {
    if (index == 0) {
      return true;
    } else if (listData[index - 1].isCompleted == 1) {
      return true;
    } else if (index != listData.length - 1 &&
        listData[index + 1].dayNumber == (nextDay).toString()) {
      return true;
    } else if (listData[listData.length - 2].isCompleted == 1 &&
        index == listData.length - 1) {
      return true;
    } else if (int.parse(listData[index].dayNumber!) == nextDay ||
        int.parse(listData[index].dayNumber!) == presentDay) {
      return true;
    } else if (int.parse(listData[index].dayNumber!) < presentDay! &&
        listData[index].isCompleted == 0) {
      return true;
    } else {
      return false;
    }
    // ((index == 0) || listData[index-1].isCompleted == 1)
  }

  getOpacity(int index, List<ChildProgramDayModel> listData) {
    if (index == 0) {
      return 1.0;
    } else if (listData[index - 1].isCompleted == 1) {
      return 1.0;
    } else if (index != listData.length - 1 &&
        listData[index + 1].dayNumber == (presentDay! + 1).toString()) {
      return 1.0;
    } else if (listData[listData.length - 2].isCompleted == 1 &&
        index == listData.length - 1) {
      return 1.0;
    } else if (int.parse(listData[index].dayNumber!) == nextDay ||
        int.parse(listData[index].dayNumber!) == presentDay) {
      return 1.0;
    } else if (int.parse(listData[index].dayNumber!) < presentDay! &&
        listData[index].isCompleted == 0) {
      return 1.0;
    } else {
      return 0.4;
    }
  }

  mainView() {
    return ImageFiltered(
      imageFilter: (widget.showBlur)
          ? ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5)
          : ui.ImageFilter.blur(sigmaX: 0, sigmaY: 0),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 1.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  // "Day ${widget.day} Meal Plan",
                  (selectedDay == null || presentDay == 0)
                      ? "Detox Plan"
                      : "Day ${selectedDay} Detox Plan",
                  style: TextStyle(
                      fontFamily: eUser().mainHeadingFont,
                      color: eUser().mainHeadingColor,
                      fontSize: eUser().mainHeadingFontSize),
                ),
                (widget.mealNote == "null" || widget.mealNote == "")
                    ? const SizedBox()
                    : GestureDetector(
                        onTap: () {
                          print("meal note : ${widget.mealNote}");
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setState(() {
                              showMoreBenefitsTextSheet(widget.mealNote,
                                  isMealNote: true);
                            });
                          });
                          // Future.delayed(const Duration(seconds: 0))
                          //     .then((value) {
                          //   return showMoreBenefitsTextSheet(widget.mealNote,
                          //       isMealNote: true);
                          // });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 1.h, horizontal: 3.w),
                          decoration: BoxDecoration(
                            color: gsecondaryColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: gMainColor, width: 1),
                          ),
                          child: Text(
                            'Important Note',
                            style: TextStyle(
                              fontFamily: kFontMedium,
                              color: gWhiteColor,
                              fontSize: 13.dp,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
            if (presentDay == 0 && selectedDay == 0)
              Text(
                (presentDay == 0)
                    ? 'Your Detox will start from tomorrow'
                    : 'Day ${presentDay} of Day ${totalDays}',
                style: TextStyle(
                    fontFamily: kFontMedium,
                    color: eUser().mainHeadingColor,
                    fontSize: 12.dp),
              ),
            // not showing these when we came from slide screen
            // Visibility(
            //   visible: !widget.viewDay1Details,
            //   child: SizedBox(
            //     height: 1.h,
            //   ),
            // ),
            SizedBox(height: 1.h),
            ...groupList(),
            // if (presentDay != 0)
            //   Visibility(
            //     visible: (statusList.isNotEmpty &&
            //             statusList.values.any((element) => element
            //                 .toString()
            //                 .toLowerCase()
            //                 .contains('unfollowed'))) ||
            //         !widget.viewDay1Details,
            //     child: IgnorePointer(
            //       ignoring:
            //           isDayCompleted == true || (selectedDay != presentDay),
            //       child: Container(
            //         height: 15.h,
            //         margin:
            //             EdgeInsets.symmetric(horizontal: 0.w, vertical: 1.h),
            //         padding: EdgeInsets.symmetric(horizontal: 3.w),
            //         decoration: BoxDecoration(
            //           color: Colors.white,
            //           borderRadius: BorderRadius.circular(5),
            //           boxShadow: [
            //             BoxShadow(
            //               color: Colors.grey.withOpacity(0.3),
            //               blurRadius: 20,
            //               offset: const Offset(2, 10),
            //             ),
            //           ],
            //         ),
            //         child: TextFormField(
            //           controller: commentController,
            //           cursorColor: gPrimaryColor,
            //           onEditingComplete: () {
            //             Map<String, dynamic> storeMealDataLocally = {
            //               "day": presentDay.toString(),
            //               "selected_meal": statusList.toString(),
            //               "comments": commentController.text
            //             };
            //             // _pref!.setString(AppConfig.STORE_MEAL_DATA,
            //             //     json.encode(storeMealDataLocally));
            //           },
            //           style: TextStyle(
            //               fontFamily: kFontBook,
            //               color: gTextColor,
            //               fontSize: 12.dp),
            //           decoration: InputDecoration(
            //             suffixIcon: commentController.text.isEmpty ||
            //                     isDayCompleted != null
            //                 ? SizedBox()
            //                 : InkWell(
            //                     onTap: () {
            //                       commentController.clear();
            //                     },
            //                     child: const Icon(
            //                       Icons.close,
            //                       color: gTextColor,
            //                     ),
            //                   ),
            //             hintText: "Comments",
            //             border: InputBorder.none,
            //             hintStyle: TextStyle(
            //               fontFamily: "GothamBook",
            //               color: gTextColor,
            //               fontSize: 9.dp,
            //             ),
            //           ),
            //           textInputAction: TextInputAction.next,
            //           textAlign: TextAlign.start,
            //           keyboardType: TextInputType.emailAddress,
            //         ),
            //       ),
            //     ),
            //   ),
            // if (presentDay != 0)
            //   Visibility(
            //     visible:
            //         (isDayCompleted == false && isTrackerSubmitted == false),
            //     // buttonVisibility(),
            //     child: Center(
            //       child: IntrinsicWidth(
            //         child: GestureDetector(
            //           onTap: isSent
            //               ? null
            //               :
            //               // (){
            //               //   print("statusList.length: ${statusList.length}");
            //               //   print("lst.length ${lst.length}");
            //               //
            //               // },
            //               (statusList.length != lst.length)
            //                   ? () => AppConfig().showSnackbar(context,
            //                       "Please complete the Meal Plan Status",
            //                       isError: true)
            //                   : () {
            //                       print("this one $presentDay");
            //                       // for (int i = 0; i < presentDay!; i++) {
            //                       //   print(presentDay);
            //                       //   if (listData[i].isCompleted == 0 &&
            //                       //       i + 1 != selectedDay!) {
            //                       //     AppConfig().showSnackbar(context,
            //                       //         "Please Complete Day ${listData[i].dayNumber}",
            //                       //         isError: true);
            //                       //     break;
            //                       //   } else if (listData[i].isCompleted == 1) {
            //                       //     print("completed already");
            //                       //   } else if (i + 1 == presentDay ||
            //                       //       i + 1 == selectedDay) {
            //                       //     print("u can access $presentDay");
            //                       sendData();
            //                       //   break;
            //                       // } else {
            //                       //   print("u r trying else");
            //                       // }
            //                       // }
            //                     },
            //           child: Container(
            //             margin: EdgeInsets.symmetric(vertical: 2.h),
            //             padding: EdgeInsets.symmetric(
            //                 horizontal: 5.w, vertical: 1.5.h),
            //             // width:
            //             //     btnText.length > 22 ? 75.w : 60.w,
            //             // height: 5.h,
            //             decoration: BoxDecoration(
            //               color: (statusList.length == lst.length)
            //                   ? eUser().buttonColor
            //                   : tableHeadingBg,
            //               borderRadius:
            //                   BorderRadius.circular(eUser().buttonBorderRadius),
            //               // border: Border.all(color: eUser().buttonBorderColor,
            //               //     width: eUser().buttonBorderWidth),
            //             ),
            //             child: Center(
            //               child: isSent
            //                   ? buildThreeBounceIndicator(color: gWhiteColor)
            //                   : Text(
            //                       btnText,
            //                       // 'Proceed to Day $proceedToDay',
            //                       style: TextStyle(
            //                         fontFamily: eUser().buttonTextFont,
            //                         color: eUser().buttonTextColor,
            //                         // color: (statusList.length != lst.length) ? gPrimaryColor : gMainColor,
            //                         fontSize: eUser().buttonTextSize,
            //                       ),
            //                     ),
            //             ),
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            Visibility(
              visible: (selectedDay! <= presentDay!) && !isTrackerSubmitted,
              child: Center(
                child: IntrinsicWidth(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => MealTrackerScreen(
                            phases: "2",
                            proceedProgramDayModel: SubmitMealPlanTrackerModel(
                              day: selectedDay.toString(),
                              mealPlanType: "1",
                            ),
                            trackerVideoLink: widget.trackerVideoLink,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2.h),
                      padding: EdgeInsets.symmetric(
                          horizontal: 5.w, vertical: 1.5.h),
                      decoration: BoxDecoration(
                        color: eUser().buttonColor,
                        borderRadius:
                            BorderRadius.circular(eUser().buttonBorderRadius),
                      ),
                      child: Center(
                        child: isSent
                            ? buildThreeBounceIndicator(color: gWhiteColor)
                            : Text(
                                "Tracker",
                                style: TextStyle(
                                  fontFamily: eUser().buttonTextFont,
                                  color: eUser().buttonTextColor,
                                  fontSize: eUser().buttonTextSize,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: isTrackerSubmitted,
              // (isDayCompleted == true && isTrackerSubmitted == true),
              // (!buttonVisibility() &&
              //     ((presentDay ?? 0) >= (selectedDay ?? 1)) &&
              //     !widget.viewDay1Details),
              child: Center(
                child: IntrinsicWidth(
                  child: Container(
                    padding: EdgeInsets.all(8),
                    margin: EdgeInsets.symmetric(vertical: 5),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                                color: gPrimaryColor, shape: BoxShape.circle),
                            child: Center(
                              child: Icon(
                                Icons.done_outlined,
                                color: gWhiteColor,
                                size: 3.h,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 8,
                          ),
                          Text(
                            // "Day ${widget.day} Meal Plan",
                            "Day ${selectedDay} Submitted",
                            style: TextStyle(
                                fontFamily: eUser().mainHeadingFont,
                                color: gTextColor,
                                fontSize: eUser().mainHeadingFontSize),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  groupList() {
    List<Column> _data = [];

    mealPlanData1.forEach((dayTime, value) {
      print("dayTime ===> $dayTime");
      for (var element in value) {
        print("values ==> ${element.toJson()}");
      }

      _data.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Text(
                dayTime,
                style: TextStyle(
                  height: 1.5,
                  color: MealPlanConstants().mealNameTextColor,
                  fontSize: 15.dp,
                  fontFamily: MealPlanConstants().mealNameFont,
                ),
              ),
            ),
            ...value.map((e) {
              final a = e.recipeVideoUrl;

              final file = a?.split(".").last;

              String format = file.toString();

              print("video : $format");

              print("Item Thumbnail : ${e.itemImage}");

              print("indexssss : ${value.indexOf(e)}");

              String ben = (e.benefits != null || e.benefits != "")
                  ? e.benefits!.replaceAll(RegExp(r'[^\w\s]+'), '')
                  : '';

              print("benefits : ${e.name} ${ben.length}");

              return Column(
                children: [
                  Container(
                    height: 140,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ThumbnailWidget(
                          mealName: e.mealTypeName,
                          thumbnail:
                              (e.flavours != null && e.flavours!.isNotEmpty)
                                  ? e.flavours!.first.thumbnail ?? e.itemImage
                                  : e.itemImage,
                          type: e.type,
                          func: e.type == 'item'
                              ? (e.howToPrepare == null)
                                  ? () {
                                      AppConfig().showSnackbar(
                                          context, "No Recipe Found",
                                          isError: true, bottomPadding: 10);
                                    }
                                  : () {
                                      format == "mp4" || format == "mp3"
                                          ? Get.to(
                                              () => MealPlanPortraitVideo(
                                                videoUrl:
                                                    e.recipeVideoUrl ?? '',
                                                heading:
                                                    e.mealTypeName == "null" ||
                                                            e.mealTypeName == ""
                                                        ? e.name ?? ''
                                                        : e.mealTypeName ?? '',
                                                videoType:
                                                    e.mealTypeName == "null" ||
                                                            e.mealTypeName == ""
                                                        ? e.name ?? ''
                                                        : e.mealTypeName ?? '',
                                              ),
                                            )
                                          : Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    MealPlanRecipeDetails(
                                                  mealPlanRecipe: e,
                                                  isFromProgram: true,
                                                ),
                                              ),
                                            );
                                    }
                              : (e.url!.split('.').last == "pdf")
                                  ? () async {
                                      print("pdf url : ${e.url}");
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ReportsPdfViewScreen(
                                            pdfUrl: e.url ?? '',
                                            title: e.name ?? '',
                                            videoType: "${e.name}_pdf",
                                          ),
                                        ),
                                      );
                                    }
                                  : () => showVideo(e),
                        ),
                        SizedBox(width: 1.5.w),
                        Expanded(
                          child: Column(
                            // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Visibility(
                                visible: e.subTitle != null ||
                                    e.subTitle!.isNotEmpty,
                                child: Text(
                                  e.subTitle ?? "* Must Have",
                                  style: TextStyle(
                                    fontSize:
                                        MealPlanConstants().mustHaveFontSize,
                                    fontFamily:
                                        MealPlanConstants().mustHaveFont,
                                    color:
                                        MealPlanConstants().mustHaveTextColor,
                                  ),
                                ),
                              ),
                              Text(
                                (e.flavours != null && e.flavours!.isNotEmpty)
                                    ? (e.flavours!.first.finalMealName ?? '')
                                    : ((e.mealTypeName == "null" ||
                                            e.mealTypeName!.isEmpty)
                                        ? (e.name ?? '')
                                        : (e.mealTypeName ?? '')),
                                style: TextStyle(
                                  fontSize:
                                      MealPlanConstants().mealNameFontSize,
                                  fontFamily: MealPlanConstants().mealNameFont,
                                  color: gHintTextColor,
                                ),
                              ),
                              SizedBox(height: 1.5.h),
                              SizedBox(height: 0.5.h),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                ],
              );
            }).toList(),
          ],
        ),
      );
    });
    return _data;
  }

  showVideo(ChildMealPlanDetailsModel1 e) async {
    print("url : ${e.url!.split('.').last}");
    if (e.url!.split('.').last == "mp4" || e.url!.split('.').last == "mp3") {
      // setState(() {
      //   isEnabled = !isEnabled;
      //   videoName = e.name!;
      //   mealTime = e.mealTime!;
      // });
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (ctx) => MealPlanPortraitVideo(
                    videoUrl: e.url ?? '',
                    heading: e.name ?? '',
                    videoType: e.name ?? '',
                  )));

      // YogaVideoPlayer(
      //   url: e.url.toString(),
      // );
      // initChewieView(e.url);
      // initVideoView(e.url);
    } else {
      print(e.url);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReportsPdfViewScreen(
            pdfUrl: e.url ?? '',
            title: e.name ?? '',
            videoType: "${e.name}_pdf",
          ),
        ),
      );
      // if (await canLaunchUrl(Uri.parse(e.url ?? ''))) {
      //   launch(e.url ?? '');
      // } else {
      //   // can't launch url, there is some error
      //   throw "Could not launch ${e.url}";
      // }
      // setState(() {
      //   isEnabled = !isEnabled;
      //   videoName = e.name!;
      //   mealTime = e.mealTime!;
      // });
      // YogaVideoPlayer(
      //   url: e.url.toString(),
      // );
      // initChewieView(e.url);
      // Navigator.push(context,
      //     MaterialPageRoute(builder: (ctx) => Mp3Widget(url: e.url ?? '')));
    }

    // _init(e.url);
    // Navigator.push(context, MaterialPageRoute(builder: (ctx)=> YogaVideoScreen(yogaDetails: e.toJson(),day: widget.day,)));
  }

  showMoreBenefitsTextSheet(String text, {bool isMealNote = false}) {
    return AppConfig().showSheet(
        context,
        Padding(
          padding: EdgeInsets.only(left: 5.w),
          child: isMealNote
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Important Note : ',
                        style: TextStyle(
                            fontFamily: eUser().mainHeadingFont,
                            color: eUser().mainHeadingColor,
                            fontSize: eUser().mainHeadingFontSize),
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    Align(
                      alignment: Alignment.center,
                      child: HtmlWidget(
                        text,
                        // style: AllListText().subHeadingText(),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ...text.split('* ').map((element) {
                      if (element.isNotEmpty) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 0.3.h),
                              child: Icon(
                                Icons.circle_sharp,
                                color: gGreyColor,
                                size: 1.h,
                              ),
                            ),
                            SizedBox(width: 0.5.w),
                            Expanded(
                              child: Text(
                                element,
                                style: TextStyle(
                                    fontFamily: eUser().userTextFieldFont,
                                    height: 1.2,
                                    color: eUser().userTextFieldColor,
                                    fontSize:
                                        eUser().userTextFieldHintFontSize),
                              ),
                            ),
                          ],
                        );
                      } else {
                        return const SizedBox();
                      }
                    }),
                    SizedBox(height: 1.h)
                  ],
                ),
        ),
        bottomSheetHeight: 50.h,
        circleIcon: bsHeadBulbIcon,
        isDismissible: true,
        isSheetCloseNeeded: true, sheetCloseOnTap: () {
      Navigator.pop(context);
    });
  }

  void onChangedDummyTab(int index) {
    setState(() {
      planStatus = index;
    });
  }

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  bool isSent = false;

  void sendData() async {
    setState(() {
      isSent = true;
    });
    SubmitMealPlanTrackerModel? model;
    List<PatientMealTracking> tracking = [];

    print(tracking);
    model = SubmitMealPlanTrackerModel(
      patientMealTracking: tracking,
      day: selectedDay.toString(),
      mealPlanType: "1",
    );
    List dummy = [];
    model.patientMealTracking!.forEach((element) {
      dummy.add(jsonEncode(element.toJson()));
    });
    print('dummy: $dummy');

    final result = await ProgramService(repository: repository)
        .submitMealPlanService(model);

    print("result: $result");

    if (result.runtimeType == GetProceedModel) {
      setState(() {
        isSent = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => MealTrackerScreen(
            phases: "2",
            proceedProgramDayModel: model,
            trackerVideoLink: widget.trackerVideoLink,
          ),
          //     TrackerUI(
          //   proceedProgramDayModel: model,
          //   from: ProgramMealType.detox.name,
          //   trackerVideoLink: widget.trackerVideoLink,
          // ),
        ),
      );
    } else {
      setState(() {
        isSent = false;
      });
      ErrorModel model = result as ErrorModel;
      AppConfig().showSnackbar(context, model.message ?? '', isError: true);
    }

    // showSymptomsTrackerSheet(context, model);
  }
}
