import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:http/http.dart' as http;

import '../../../model/combined_meal_model/detox_nourish_model/child_detox_model.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/combined_meal_model/new_detox_model.dart';
import '../../../model/combined_meal_model/new_healing_model.dart';
import '../../../model/error_model.dart';
import '../../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../../model/program_model/program_days_model/child_program_day.dart';
import '../../../repository/api_service.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../services/program_service/program_service.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import '../../../widgets/unfocus_widget.dart';
import '../../../widgets/widgets.dart';
import '../../combined_meal_plan/combined_meal_screen.dart';
import '../../combined_meal_plan/day_tracker.dart';
import '../../combined_meal_plan/meal_plan_portrait_video.dart';
import '../../combined_meal_plan/tracker_widgets/new_tracker_screen.dart';
import '../../combined_meal_plan/widgets/thumbnail_widget.dart';
import '../../prepratory plan/new/meal_plan_recipe_details.dart';

class HealingPlan extends StatefulWidget {
  final String? transStage;
  final String? receipeVideoLink;
  final String? trackerVideoLink;
  final bool viewDay1Details;
  final bool showBlur;
  final String mealNote;
  final bool isNourishStarted;
  final TabController tabIndex;
  final ValueSetter<bool>? onChanged;
  final NewDetoxModel? detoxModel;
  final NewHealingModel? healingModel;
  const HealingPlan({
    Key? key,
    this.transStage,
    this.receipeVideoLink,
    this.trackerVideoLink,
    this.viewDay1Details = false,
    this.showBlur = false,
    this.isNourishStarted = false,
    this.onChanged,
    required this.tabIndex,
    this.detoxModel,
    this.healingModel,
    required this.mealNote,
  }) : super(key: key);

  @override
  State<HealingPlan> createState() => _HealingPlanState();
}

class _HealingPlanState extends State<HealingPlan> {
  int planStatus = 0;
  String headerText = "";
  Color textColor = gWhiteColor;
  String? planNotePdfLink;
  bool showToolTip = true;
  bool shoppingToolTip = true;

  String btnText = "Next";

  bool isLoading = false;

  String errorMsg = 'Something Went Wrong!';

  List<ChildMealPlanDetailsModel1>? shoppingData;

  Map<String, List<ChildMealPlanDetailsModel1>> mealPlanData1 = {};

  final tableHeadingBg = gHintTextColor.withOpacity(0.4);

  int? nextDay;
  int? presentDay;
  int? selectedDay;
  bool? isDayCompleted;
  bool? isTrackerSubmitted;
  List<ChildProgramDayModel> listData = [];

  bool isOpened = false;

  /// this is used to show the alert when previous day tracker and meal data not submitted
  showMoreTextSheet(String? dayNumber, {bool? previousDay = false}) {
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
                    "It is key to complete your Previous day tracker before moving on to the Current day. ",
                    style: TextStyle(
                        fontSize: subHeadingFont,
                        fontFamily: kFontBook,
                        height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  previousDay!
                      ? GestureDetector(
                          onTap: () {
                            selectedDay = int.parse(dayNumber!);
                            // getMeals();
                            getMealFromDay(selectedDay!);
                            Navigator.pop(context);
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
                                'Fill Day$dayNumber',
                                style: TextStyle(
                                  fontFamily: kFontMedium,
                                  color: gWhiteColor,
                                  fontSize: 13.dp,
                                ),
                              ),
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: () {
                            selectedDay = int.parse(dayNumber!);
                            // getMeals();
                            getMealFromDay(selectedDay!);
                            Navigator.pop(context);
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
                                'Go to - Day$dayNumber',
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

  ChildDetoxModel? _childDetoxModel;
  bool isHealingCompleted = false;

  int? totalDays;

  @override
  void initState() {
    super.initState();
    getProgramData(widget.healingModel, widget.detoxModel, widget.mealNote);
  }

  getProgramData(NewHealingModel? healingModel, NewDetoxModel? detoxModel,
      String mealNote) async {
    setState(() {
      showShimmer = true;
    });

    ChildDetoxModel? _chkDetoxPlan;
    List<ChildProgramDayModel> listDetoxDay = [];

    if (detoxModel != null) {
      _chkDetoxPlan = detoxModel.value;
      if (detoxModel.totalDays != null) {
        totalDays = detoxModel.totalDays ?? 5;
      }
    }

    var detoxPresentDay = int.tryParse(_chkDetoxPlan!.currentDay!) ?? 1;
    var detoxNextDay = detoxPresentDay + 1;
    var detoxSelectedDay = detoxPresentDay;

    print("healingPresentDay: $detoxPresentDay");
    print("healingNextDay: $detoxNextDay");

    _chkDetoxPlan.details!.forEach((key, value) {
      DetoxHealingModel _model = value;
      print(_model.isDayCompleted);
      listDetoxDay.add(ChildProgramDayModel(
        dayNumber: _model.programDay,
        isCompleted: (_model.isDayCompleted != "")
            ? int.parse(_model.isDayCompleted!)
            : 0,
        isTrackerSubmitted: (_model.isTrackerSubmitted != "")
            ? int.parse(_model.isTrackerSubmitted!)
            : 0,
      ));
    });

    for (var element in listDetoxDay) {
      if (int.parse(element.dayNumber!) == detoxPresentDay) {
        isDayCompleted = element.isTrackerSubmitted == 1 ? true : false;
      }
    }

    if (_chkDetoxPlan.isDetoxCompleted == "1") {
      for (int i = 0; i < detoxPresentDay; i++) {
        print("healing present days : ${listDetoxDay[i].isTrackerSubmitted}");
        if (listDetoxDay[i].isTrackerSubmitted == 0 &&
            i + 1 == detoxSelectedDay) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            print("Healing Pop Up");
            setState(() {
              showPendingDetoxPlan(listDetoxDay[i].dayNumber);
            });
          });
          break;
        }
      }
    }

    if (healingModel != null) {
      _childDetoxModel = healingModel.value!;

      print("meal note : $mealNote");

      if (mealNote == "null" || mealNote == "") {
      } else {
        Future.delayed(const Duration(seconds: 0)).then((value) {
          return showMoreBenefitsTextSheet(mealNote, isMealNote: true);
        });
      }

      if (healingModel.totalDays != null) {
        totalDays = healingModel.totalDays ?? 5;
      }
    }

    print('healing.values:${healingModel!.value!.details!.entries}');
    healingModel.value!.details!.forEach((key, value) {
      print("day: $key");
      print(value.toMap());
      value.data!.forEach((k, v1) {
        print("$k -- $v1");
      });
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

    if (_childDetoxModel!.isHealingCompleted != null) {
      isHealingCompleted = (_childDetoxModel!.isHealingCompleted == "0" ||
          _childDetoxModel!.isHealingCompleted == "null")
          ? false
          : true;
    }

    _childDetoxModel!.details!.forEach((key, value) {
      print("value==> $key $value");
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

    getMealFromDay(presentDay!);

    listData.forEach((element) {
      if (int.parse(element.dayNumber!) == presentDay) {
        isDayCompleted = element.isCompleted == 1 ? true : false;
        isTrackerSubmitted = element.isTrackerSubmitted == 1 ? true : false;
      }
    });

    for (int i = 0; i < presentDay!; i++) {
      print(presentDay);
      if (listData[i].isTrackerSubmitted == 0 && i + 1 != selectedDay!) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showMoreTextSheet(listData[i].dayNumber);
        });
        break;
      }
    }
  }

  List<ChildProgramDayModel> listDetoxDay = [];
  bool isDetoxDayCompleted = false;

  showPendingDetoxPlan(String? dayNumber, {bool? previousDay = false}) {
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
                    "It is key to complete your Detox day tracker before moving on to the Healing.",
                    style: TextStyle(
                        fontSize: subHeadingFont,
                        fontFamily: kFontBook,
                        height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                const CombinedPrepMealTransScreen(stage: 1),
                          ),
                        );
                      });
                      // Get.to(() => CombinedPrepMealTransScreen(
                      //       stage: 2,
                      //     ));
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
                          'Fill Detox Day $dayNumber',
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
    return PopScope(
      canPop: false,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 0.8),
        child: SafeArea(
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: backgroundWidgetForPIP(),
          ),
        ),
      ),
    );
  }

  bool showShimmer = false;
  dayItems(int index) {
    final item = listData[index];
    final int dayNumber = int.parse(item.dayNumber!);

    bool isSelected = (dayNumber == selectedDay);
    bool isPresentDay = (dayNumber == presentDay);
    bool isNextDay = (dayNumber == nextDay);
    bool isCompleted = (item.isCompleted == 1);

    // ----------------------------
    // DAY TAP LOGIC
    // ----------------------------

    void handleTap() {
      setState(() {
        showShimmer = true;
        selectedDay = dayNumber;
        isDayCompleted = item.isCompleted == 1;
        isTrackerSubmitted = item.isTrackerSubmitted == 1;
      });

      // Load meals
      getMealFromDay(dayNumber);

      // For Day 1 → no validation
      if (dayNumber == 1) return;

      // Check previous days
      for (int i = 0; i < presentDay! - 1; i++) {
        if (listData[i].isTrackerSubmitted == 0 && index != i) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showMoreTextSheet(listData[i].dayNumber);
          });
          break;
        }
      }
    }

    // Only clickable if view mode OR allowed by logic
    bool isClickable = widget.viewDay1Details || checkOnTapCondition(index, listData);

    return GestureDetector(
      onTap: isClickable ? handleTap : () {},
      child: Opacity(
        opacity: widget.viewDay1Details ? 1.0 : getOpacity(index, listData),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 0.h, horizontal: 1.w),
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: MealPlanConstants().dayBorderColor,
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(15),
            ),

            // ----------------------------
            // BACKGROUND COLOR LOGIC
            // ----------------------------
            color: isSelected
                ? kNumberCircleAmber
                : isCompleted
                ? MealPlanConstants().dayBgSelectedColor
                : isPresentDay
                ? MealPlanConstants().dayBgPresentdayColor
                : MealPlanConstants().dayBgNormalColor,
          ),
          child: Center(
            child: Text(
              "DAY $dayNumber",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: (isPresentDay || isNextDay)
                    ? MealPlanConstants().presentDayTextSize
                    : MealPlanConstants().DisableDayTextSize,
                fontFamily: (isPresentDay || isNextDay)
                    ? MealPlanConstants().dayTextFontFamily
                    : MealPlanConstants().dayUnSelectedTextFontFamily,
                color: (isCompleted || isPresentDay)
                    ? MealPlanConstants().dayTextSelectedColor
                    : MealPlanConstants().dayTextColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  getMealFromDay(int day) {
    lst.clear();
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

  backgroundWidgetForPIP() {
    return IgnorePointer(
      ignoring: widget.showBlur,
      child: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.shortestSide > 600
              ? 50.w
              : double.maxFinite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Visibility(
                // visible: !widget.viewDay1Details,
                child: Container(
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
              ),
              Expanded(
                child: (isLoading)
                    ? Center(
                  child: buildCircularIndicator(),
                )
                    : (mealPlanData1 != null)
                    ? UnfocusWidget(
                  child: SizedBox(
                    child: SingleChildScrollView(
                      child: (showShimmer)
                          ? IgnorePointer(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey.withOpacity(0.3),
                            highlightColor:
                            Colors.grey.withOpacity(0.7),
                            child: mainView(),
                          ))
                          : mainView(),
                    ),
                  ),
                )
                    : SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  mainView() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                // "Day ${widget.day} Meal Plan",
                (selectedDay == null || presentDay == 0)
                    ? "Healing Plan"
                    : "Day ${selectedDay} Healing Plan",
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
                  Future.delayed(const Duration(seconds: 0))
                      .then((value) {
                    return showMoreBenefitsTextSheet(widget.mealNote,
                        isMealNote: true);
                  });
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
          // not showing these when we came from slide screen
          // Visibility(
          //   visible: !widget.viewDay1Details,
          //   child: SizedBox(
          //     height: 1.h,
          //   ),
          // ),
          SizedBox(height: 1.h),
          ...groupList(),
          if (presentDay == 0 && selectedDay == 0)
            Center(
              child: Text(
                (presentDay == 0)
                    ? 'Your Healing will start from tomorrow'
                    : 'Day $presentDay of Day $totalDays',
                style: TextStyle(
                    fontFamily: kFontMedium,
                    color: eUser().mainHeadingColor,
                    fontSize: 12.dp),
              ),
            ),
          // if (presentDay != 0)
          //   Visibility(
          //     visible: (statusList.isNotEmpty &&
          //             statusList.values.any((element) => element
          //                 .toString()
          //                 .toLowerCase()
          //                 .contains('unfollowed'))) ||
          //         !widget.viewDay1Details,
          //     child: IgnorePointer(
          //       ignoring: isDayCompleted == true,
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
          //               "selected_meal": statusList.toString(),
          //               "comments": commentController.text
          //             };
          //             // _pref!.setString(AppConfig.STORE_MEAL_DATA,
          //             //     json.encode(storeMealDataLocally));
          //           },
          //           style: TextStyle(
          //               fontFamily: "GothamBook",
          //               color: gTextColor,
          //               fontSize: 11.dp),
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
          //                   // : (statusList.values.any((element) => element.toString().toLowerCase() == 'unfollowed') && commentController.text.isEmpty)
          //                   // ? () => AppConfig().showSnackbar(context, "Please Mention the comments why you unfollowed?", isError: true)
          //                   : () {
          //                       // print("this one $presentDay");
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
          //                       //     break;
          //                       //   } else {
          //                       //     print("u r trying else");
          //                       //   }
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
            visible: (selectedDay! > presentDay!)
                ? false // ❌ future day → hide
                : (selectedDay == presentDay)
                ? (isTrackerSubmitted == false
                // && DateTime.now().hour >= 18
            ) // ✅ today after 6 PM
                : (isTrackerSubmitted ==
                false), // ✅ past day if not submitted
            child: Center(
              child: IntrinsicWidth(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => MealTrackerScreen(
                          phases: "3",
                          proceedProgramDayModel: SubmitMealPlanTrackerModel(
                            day: selectedDay.toString(),
                            mealPlanType: "2",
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
                    // width:
                    //     btnText.length > 22 ? 75.w : 60.w,
                    // height: 5.h,
                    decoration: BoxDecoration(
                      color: eUser().buttonColor,
                      // (statusList.length == lst.length)
                      //     ? eUser().buttonColor
                      //     : tableHeadingBg,
                      borderRadius:
                      BorderRadius.circular(eUser().buttonBorderRadius),
                      // border: Border.all(color: eUser().buttonBorderColor,
                      //     width: eUser().buttonBorderWidth),
                    ),
                    child: Center(
                      child: isSent
                          ? buildThreeBounceIndicator(color: gWhiteColor)
                          : Text(
                        "Tracker",
                        // 'Proceed to Day $proceedToDay',
                        style: TextStyle(
                          fontFamily: eUser().buttonTextFont,
                          color: eUser().buttonTextColor,
                          // color: (statusList.length != lst.length) ? gPrimaryColor : gMainColor,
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
            visible: isTrackerSubmitted == true,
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
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                              color: gPrimaryColor, shape: BoxShape.circle),
                          child: Center(
                            child: Icon(
                              Icons.done_outlined,
                              color: gWhiteColor,
                              size: 3.h,
                            ),
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          // "Day ${widget.day} Meal Plan",
                          "Day $selectedDay Submitted",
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
    );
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
    print("=>>$index ${listData[index].dayNumber} $presentDay");
    if (index == 0) {
      return 1.0;
    } else if (listData[index - 1].isCompleted == 1) {
      print("else if1");
      return 1.0;
    } else if (index != listData.length - 1 &&
        listData[index + 1].dayNumber == (presentDay! + 1).toString()) {
      print("else if2");
      return 1.0;
    } else if (listData[listData.length - 2].isCompleted == 1 &&
        index == listData.length - 1) {
      print("else if3");
      return 1.0;
    } else if (int.parse(listData[index].dayNumber!) == nextDay ||
        int.parse(listData[index].dayNumber!) == presentDay) {
      print("else if4");
      return 1.0;
    } else if (int.parse(listData[index].dayNumber!) < presentDay! &&
        listData[index].isCompleted == 0) {
      print("else if5");
      return 1.0;
    } else {
      return 0.4;
    }
  }

  groupList() {
    List<Column> _data = [];

    ChildMealPlanDetailsModel1 firstItem =
        mealPlanData1.values.expand((list) => list).firstWhere(
              (e) => e.type == 'item',
            );

    mealPlanData1.forEach((dayTime, value) {
      _data.add(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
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
            final isTooltipTarget = firstItem != null && e == firstItem;

            final a = e.recipeVideoUrl;
            final file = a?.split(".").last;
            String format = file.toString();

            print("video : $format");
            print("indexs : ${value.indexOf(e)}");

            String ben = (e.benefits != null || e.benefits != "")
                ? e.benefits!.replaceAll(RegExp(r'[^\w\s]+'), '')
                : '';

            print("benefits : ${e.name} ${ben.length}");

            Widget thumbnail = ThumbnailWidget(
              mealName: e.mealTypeName,
              thumbnail: (e.flavours != null && e.flavours!.isNotEmpty)
                  ? e.flavours!.first.thumbnail ?? e.itemImage
                  : e.itemImage,
              type: e.type,
              func: e.type == 'item'
                  ? (e.howToPrepare == null)
                      ? () => AppConfig().showSnackbar(
                          context, "No Recipe Found",
                          isError: true, bottomPadding: 10)
                      : () {
                          setState(() => showToolTip = false);
                          format == "mp4" || format == "mp3"
                              ? Get.to(() => MealPlanPortraitVideo(
                                    videoUrl: e.recipeVideoUrl ?? '',
                                    heading: (e.mealTypeName?.isEmpty ?? true)
                                        ? e.name ?? ''
                                        : e.mealTypeName!,
                                    videoType: (e.mealTypeName?.isEmpty ?? true)
                                        ? e.name ?? ''
                                        : e.mealTypeName!,
                                  ))
                              : Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MealPlanRecipeDetails(
                                        mealPlanRecipe: e, isFromProgram: true),
                                  ),
                                );
                        }
                  : () => showVideo(e),
            );

            return Column(
              children: [
                Container(
                  height: 140,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      thumbnail,
                      SizedBox(width: 1.5.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Visibility(
                              visible:
                                  e.subTitle != null || e.subTitle!.isNotEmpty,
                              child: Text(
                                e.subTitle ?? "* Must Have",
                                style: TextStyle(
                                  fontSize:
                                      MealPlanConstants().mustHaveFontSize,
                                  fontFamily: MealPlanConstants().mustHaveFont,
                                  color: MealPlanConstants().mustHaveTextColor,
                                ),
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              (e.flavours != null && e.flavours!.isNotEmpty)
                                  ? (e.flavours!.first.finalMealName ?? '')
                                  : ((e.mealTypeName == "null" ||
                                          e.mealTypeName!.isEmpty)
                                      ? (e.name ?? '')
                                      : (e.mealTypeName ?? '')),
                              style: TextStyle(
                                fontSize: MealPlanConstants().mealNameFontSize,
                                fontFamily: MealPlanConstants().mealNameFont,
                                color: gHintTextColor,
                              ),
                            ),
                            SizedBox(height: 1.5.h),
                            // e.type == "item"
                            //     ? (e.benefits != null || e.benefits != "")
                            //     ? RichText(
                            //   textAlign: TextAlign.start,
                            //   text: TextSpan(
                            //     children: [
                            //       TextSpan(
                            //         text: ben.substring(
                            //             0,
                            //             int.parse(
                            //                 "${(ben.length * 0.208).toInt()}")) +
                            //             "...",
                            //         style: TextStyle(
                            //             height: 1.6,
                            //             fontFamily: kFontBook,
                            //             color: eUser().mainHeadingColor,
                            //             fontSize: bottomSheetSubHeadingSFontSize),
                            //       ),
                            //       WidgetSpan(
                            //         child: InkWell(
                            //           mouseCursor: SystemMouseCursors.click,
                            //           onTap: () {
                            //             showMoreBenefitsTextSheet(e.benefits ?? '');
                            //           },
                            //           child: Text(
                            //             "read more",
                            //             style: TextStyle(
                            //                 height: 1.6,
                            //                 fontFamily: kFontBook,
                            //                 color: gsecondaryColor,
                            //                 fontSize: bottomSheetSubHeadingSFontSize),
                            //           ),
                            //         ),
                            //       )
                            //     ],
                            //   ),
                            //   textScaler: TextScaler.linear(0.85),
                            // )
                            //     : const SizedBox()
                            //     : const SizedBox(),
                            SizedBox(height: 4),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider()
              ],
            );
          }).toList(),
        ],
      ));
    });

    return _data;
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
                                element ?? '',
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

  List lst = [];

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
      mealPlanType: "2",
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
            phases: "3",
            proceedProgramDayModel: model,
            trackerVideoLink: widget.trackerVideoLink,
          ),

        ),
      );
    } else {
      setState(() {
        isSent = false;
      });
      ErrorModel model = result as ErrorModel;
      AppConfig().showSnackbar(context, model.message ?? '', isError: true);
    }
  }

  showVideo(ChildMealPlanDetailsModel1 e) async {
    print("url : ${e.url!.split('.').last}");
    if (e.url!.split('.').last == "mp4" || e.url!.split('.').last == "mp3") {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (ctx) => MealPlanPortraitVideo(
                    videoUrl: e.url ?? '',
                    heading: e.name ?? '',
                    videoType: e.name ?? '',
                  )));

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
    }
 }
}
