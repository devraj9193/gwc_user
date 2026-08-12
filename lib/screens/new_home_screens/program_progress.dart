import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../model/combined_meal_model/combined_meal_model.dart';
import '../../model/combined_meal_model/detox_nourish_model/child_detox_model.dart';
import '../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../model/error_model.dart';
import '../../model/program_model/program_days_model/child_program_day.dart';
import '../../repository/api_service.dart';
import '../../repository/program_repository/program_repository.dart';
import '../../services/program_service/program_service.dart';
import '../../widgets/constants.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../home_screens/meal_plan_progress.dart';
import 'package:http/http.dart' as http;

class ProgramProgress extends StatefulWidget {
  const ProgramProgress({Key? key}) : super(key: key);

  @override
  State<ProgramProgress> createState() => _ProgramProgressState();
}

class _ProgramProgressState extends State<ProgramProgress> {
  bool visible = true;

  String? phaseTitle;

  ChildDetoxModel? _childDetoxModel, _childHealingModel;

  List colors = [
    Color(0xffFA8484),
    Color(0xff6670E2),
    Color(0xffFF7EA4),
    Color(0xffFA8484),
    Color(0xff6670E2),
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          visible = false;
        });
      }
    });
    getProgramData();
  }

  int totalPrep = 2;
  int selectedPrepDay = 1;

  int totalDetox = 5;
  int totalHealing = 4;
  int totalNourish = 4;

  bool isPrepCompleted = false;
  int? prepPresentDay;
  bool isDetoxCompleted = false;
  bool isHealingCompleted = false;
  bool isNourishStarted = false;
  bool isHealingStarted = false;

  getProgramData() async {
    final result =
        await ProgramService(repository: repository).getCombinedMealService();
    print("result: $result");

    if (result.runtimeType == CombinedMealModel) {
      print("meal plan");
      CombinedMealModel model = result as CombinedMealModel;

      _childDetoxModel = model.detox!.value!;
      isDetoxCompleted = _childDetoxModel!.isDetoxCompleted == "1" ? true : false;
      _childHealingModel = model.healing!.value!;

      if (model.detox != null && !isDetoxCompleted) {

          totalDetox = model.detox!.totalDays ?? 5;
          isHealingStarted = model.detox!.isHealingStarted ?? false;

        programSteps = 1;
        storeDetails(_childDetoxModel!, "Detox", "$totalDetox");
        print("isDetoxCompleted: ${isDetoxCompleted} ${!isDetoxCompleted}");
      }
      if (model.healing != null && isDetoxCompleted) {

          totalHealing = model.healing!.totalDays ?? 5;
          isNourishStarted = model.healing!.isNourishStarted ?? false;
          isHealingCompleted = _childHealingModel!.isHealingCompleted == "1";
        programSteps = 2;
        storeDetails(_childHealingModel!, "Healing", "$totalHealing");
      }
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
    }
    print(result);
  }

  storeDetails(ChildDetoxModel _childDetoxModel, String phase, String total) {
    presentDay = int.tryParse(_childDetoxModel.currentDay!) ?? 1;
    phaseTitle = "$phase Phase (Day$presentDay of Day$total)";
    nextDay = presentDay! + 1;
    selectedDay = presentDay;

    print("presentDay: $presentDay");
    print("nextDay: $nextDay");

    if (_childDetoxModel.isDetoxCompleted != null) {
      isDetoxCompleted =
          _childDetoxModel.isDetoxCompleted == "0" ? false : true;
    }

    _childDetoxModel.details!.forEach((key, value) {
      print("value==> $key $value");
      DetoxHealingModel _model = value as DetoxHealingModel;
      print(_model.isDayCompleted);
      listData.add(ChildProgramDayModel(
          dayNumber: _model.programDay,
          isCompleted: (_model.isDayCompleted != "")
              ? int.parse(_model.isDayCompleted!)
              : 0));
    });

    listData.forEach((element) {
      if (int.parse(element.dayNumber!) == presentDay) {
        isDayCompleted = element.isCompleted == 1 ? true : false;
      }
    });

    getMealFromDay(presentDay!);

    print(isDayCompleted);

    // listData.forEach((element) {
    //   print(element.toJson());
    // });

    print("mealPlanData1: $mealPlanData1");

    /// made || instead of &&
    /// if && -> than clap will get after isDetoxCompleted becomes 1-> this will happpens from cron or when button clicked
    /// if || -> than clap will show once last day has completed
    ///
    if ((listData.last.isCompleted == 1 ||
            _childDetoxModel.isDetoxCompleted == "1") ||
        _childDetoxModel.isDetoxCompleted == "1") {}
    for (int i = 0; i < presentDay!; i++) {
      print(presentDay);
      if (listData[i].isCompleted == 0 && i + 1 != selectedDay!) {
        WidgetsBinding.instance.addPostFrameCallback((_) {});
        break;
      }
    }
  }

  int? nextDay;
  int presentDay = 1;
  int? selectedDay;
  bool? isDayCompleted;
  List<ChildProgramDayModel> listData = [];
  bool showShimmer = false;
  bool isOpened = false;

  /// this is used to get all the days
  /// we r showing days from the list not from the total_days
  dayItems(int index) {
    return GestureDetector(
      onTap: checkOnTapCondition(index, listData)
          ? () {
              setState(() {
                showShimmer = true;
                selectedDay = int.parse(listData[index].dayNumber!);
                isDayCompleted = listData[index].isCompleted == 1;
              });
              print("isDayCompleted: $isDayCompleted");
              getMealFromDay(selectedDay!);
            }
          : () {
              print("disable");
            },
      child: Container(
        width: double.maxFinite,
        margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        padding: EdgeInsets.only(top: 2.h, left: 3.w, right: 3.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: gGreyColor.withOpacity(0.3),
              blurRadius: 15,
            ),
          ],
        ),
        child: verticalReferStepper(),
      ),
    );
  }

  /// in this param we r adding followed and unfollwed selected values with id
  /// based on that we r showing in ui
  /// we need to pass this param to the api
  Map statusList = {};

  List lst = [];
  Map<String, List<ChildMealPlanDetailsModel1>> mealPlanData1 = {};

  /// this is called when onclick of days
  getMealFromDay(int day) {
    lst.clear();
    statusList.clear();
    _childDetoxModel!.details!.forEach((key, value) {
      print("value==> $key $value");
      DetoxHealingModel _model = value as DetoxHealingModel;
      if (key == day.toString()) {
        mealPlanData1 = _model.data!;
      }
    });

    mealPlanData1.values.forEach((element) {
      element.forEach((item) {
        lst.add(item);
      });
    });

    print("isDayCompleted: ${isDayCompleted}");
    if (isDayCompleted != null && isDayCompleted == true) {
      mealPlanData1.forEach((key, value) {
        (value).forEach((element) {
          statusList.putIfAbsent(
              element.itemId, () => element.status.toString().capitalize);
        });
      });

      _childDetoxModel!.details!.forEach((key, value) {
        if (key == selectedDay.toString()) {}
      });
    }

    print(mealPlanData1);

    setState(() {
      showShimmer = false;
    });

    print(statusList.length);
    print(lst.length);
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

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Program Progress",
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: eUser().mainHeadingColor,
                  fontFamily: eUser().mainHeadingFont,
                  fontSize: eUser().buttonTextSize,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return const MealPlanProgress();
                      },
                    ),
                  );
                },
                child: Row(
                  children: [
                    Text(
                      "Details",
                      style: TextStyle(
                        color: kNumberCirclePurple,
                        fontFamily: eUser().userFieldLabelFont,
                        fontSize: eUser().resendOtpFontSize,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward,
                      color: kNumberCirclePurple,
                      size: 2.h,
                    )
                  ],
                ),
              ),
            ],
          ),
          Container(
            width: double.maxFinite,
            margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            padding: EdgeInsets.only(top: 2.h, left: 3.w, right: 3.w),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: gGreyColor.withOpacity(0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phaseTitle ?? '',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: eUser().mainHeadingColor,
                    fontFamily: eUser().mainHeadingFont,
                    fontSize: eUser().buttonTextSize,
                  ),
                ),
                SizedBox(height: 2.h),
                verticalReferStepper(),
              ],
            ),
          ),
          buildPhaseSteppers(),
          buildProgressStatus(),
        ],
      ),
    );
  }

  verticalReferStepper() {
    print("present day : $presentDay");
    return EasyStepper(
      activeStep: presentDay - 1,
      stepShape: StepShape.rRectangle,
      // reachedSteps: reachedSteps,
      stepAnimationDuration: const Duration(seconds: 2),
      stepBorderRadius: 15,
      borderThickness: 2,
      stepRadius: 28,
      finishedStepBorderColor: gPrimaryColor,
      finishedStepTextColor: gPrimaryColor,
      finishedStepIconColor: gWhiteColor,
      finishedStepBackgroundColor: gPrimaryColor,
      activeStepIconColor: kNumberCircleAmber,
      activeStepBorderColor: kNumberCircleAmber,
      activeStepTextColor: kNumberCircleAmber,
      unreachedStepBorderColor: gGreyColor,
      unreachedStepTextColor: gGreyColor,
      unreachedStepIconColor: gGreyColor,
      showLoadingAnimation: visible ? true : false,
      stepAnimationCurve: Curves.linear,
      loadingAnimation: "assets/lottie/loading_circle.json",
      lineStyle: const LineStyle(
        finishedLineColor: gPrimaryColor,
        activeLineColor: kNumberCircleAmber,
        unreachedLineColor: gGreyColor,
        defaultLineColor: gGreyColor,
        progress: 1,
        progressColor: gsecondaryColor,
        lineLength: 80,
        lineWidth: 4,
        lineSpace: 5,
        lineThickness: 2,
        lineType: LineType.dotted,
        unreachedLineType: LineType.dotted,
      ),
      steps: [
        ...listData.map(
          (e) => EasyStep(
            icon: const Icon(Icons.lock),
            title: 'Day ${e.dayNumber}',
            finishIcon: const Icon(Icons.done),
            activeIcon: const Icon(Icons.lock_open),
            customStep: e.isCompleted == 1
                ? Text(
                    "100 %",
                    style: TextStyle(
                        color: gWhiteColor,
                        fontSize: 11.sp,
                        fontFamily: kFontMedium),
                  )
                : null,
            // lineText: 'Cart Line',
          ),
        ),
        // EasyStep(
        //   icon: Icon(Icons.lock),
        //   finishIcon: Icon(Icons.done),
        //   activeIcon: Icon(Icons.lock_open),
        //   title: 'Day 2',
        // ),
        // EasyStep(
        //   icon: Icon(Icons.lock),
        //   finishIcon: Icon(Icons.done),
        //   activeIcon: Icon(Icons.lock_open),
        //   title: 'Day 3',
        // ),
        // EasyStep(
        //   icon: Icon(Icons.lock),
        //   finishIcon: Icon(Icons.done),
        //   activeIcon: Icon(Icons.lock_open),
        //   title: 'Day 4',
        // ),
        // EasyStep(
        //   icon: Icon(Icons.lock),
        //   finishIcon: Icon(Icons.done),
        //   activeIcon: Icon(Icons.lock_open),
        //   title: 'Day 5',
        // ),
        // EasyStep(
        //   icon: Icon(Icons.lock),
        //   finishIcon: Icon(Icons.done),
        //   activeIcon: Icon(Icons.lock_open),
        //   title: 'Day 6',
        // ),
      ],
    );
  }

  int? programSteps;

  buildPhaseSteppers() {
    return EasyStepper(
      activeStep: programSteps ?? 1,
      lineStyle: const LineStyle(
        lineLength: 80,
        lineThickness: 2,
        lineSpace: 0,
        lineType: LineType.normal,
        finishedLineColor: gPrimaryColor,
        activeLineColor: kNumberCircleAmber,
        unreachedLineColor: gGreyColor,
        defaultLineColor: gGreyColor,
        progress: 1,
        progressColor: gGreyColor,
        unreachedLineType: LineType.normal,
      ),
      stepRadius: 20,
      internalPadding: 0,
      finishedStepBorderColor: gPrimaryColor,
      finishedStepTextColor: gPrimaryColor,
      finishedStepIconColor: gWhiteColor,
      finishedStepBackgroundColor: gPrimaryColor,
      activeStepIconColor: kNumberCircleAmber,
      activeStepBorderColor: kNumberCircleAmber,
      activeStepTextColor: kNumberCircleAmber,
      unreachedStepBorderColor: gGreyColor,
      unreachedStepTextColor: gGreyColor,
      unreachedStepIconColor: gGreyColor,
      showLoadingAnimation: visible ? true : false,
      stepAnimationCurve: Curves.linear,
      loadingAnimation: "assets/lottie/loading_circle.json",
      steps: const [
        EasyStep(
          icon: Icon(Icons.lock),
          title: 'Prep',
          finishIcon: Icon(Icons.done),
          activeIcon: Icon(Icons.lock_open),
        ),
        EasyStep(
          icon: Icon(Icons.lock),
          title: 'Detox',
          finishIcon: Icon(Icons.done),
          activeIcon: Icon(Icons.lock_open),
        ),
        EasyStep(
          icon: Icon(Icons.lock),
          title: 'Healing',
          finishIcon: Icon(Icons.done),
          activeIcon: Icon(Icons.lock_open),
        ),
      ],
      // onStepReached: (index) => setState(() => activeStep = index),
    );
  }

  buildProgressStatus() {
    return (mealPlanData1 != null)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Meals Today",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      color: eUser().mainHeadingColor,
                      fontFamily: eUser().mainHeadingFont,
                      fontSize: eUser().buttonTextSize,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return const MealPlanProgress();
                          },
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text(
                          "Details",
                          style: TextStyle(
                            color: kNumberCirclePurple,
                            fontFamily: eUser().userFieldLabelFont,
                            fontSize: eUser().resendOtpFontSize,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: kNumberCirclePurple,
                          size: 2.h,
                        )
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 35.h,
                child: ListView(
                  physics: const ScrollPhysics(),
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...mainView(),
                  ],
                ),
              ),
            ],
          )
        : const SizedBox.shrink();
  }

  mainView() {
    List<SizedBox> _data = [];

    mealPlanData1.forEach((dayTime, value) {
      print("dayTime ===> $dayTime");
      value.forEach((element) {
        print("values ==> ${element.toJson()}");
      });

      _data.add(
        SizedBox(
          height: 35.h,
          child: ListView(
            physics: const ScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            children: [
              ...value
                  .map(
                    (e) {
                        return Stack(
                      children: [
                        Container(
                          height: 30.h,
                          width: 45.w,
                          margin: EdgeInsets.only(
                              left: 3.w, right: 3.w, top: 6.h, bottom: 2.h),
                          padding:
                              EdgeInsets.only(top: 4.h, left: 5.w, right: 5.w),
                          decoration: BoxDecoration(
                            color: colors[1],
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              topRight: Radius.circular(70),
                              bottomLeft: Radius.circular(15),
                              bottomRight: Radius.circular(15),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 5.h),
                              Text(
                                dayTime,
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: eUser().threeBounceIndicatorColor,
                                  fontFamily: eUser().mainHeadingFont,
                                  fontSize: eUser().userFieldLabelFontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                e.name ?? '',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: eUser().threeBounceIndicatorColor,
                                  fontFamily: eUser().userFieldLabelFont,
                                  fontSize: eUser().anAccountTextFontSize,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              (e.benefits != null)
                                  ? Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ...e.benefits!
                                          .split('* ')
                                          .map((element) {
                                        if (element.isNotEmpty) {
                                          return Row(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Padding(
                                                padding:
                                                EdgeInsets.only(
                                                    top: 0.3.h),
                                                child: Icon(
                                                  Icons.circle_sharp,
                                                  color: eUser().threeBounceIndicatorColor,
                                                  size: 0.7.h,
                                                ),
                                              ),
                                              SizedBox(width: 1.w),
                                              Expanded(
                                                child: Text(
                                                  element ?? '',
                                                  style: TextStyle(
                                                      fontFamily: eUser()
                                                          .userTextFieldFont,
                                                      height: 1.2,
                                                      color: eUser().threeBounceIndicatorColor,
                                                      fontSize: eUser()
                                                          .fieldSuffixTextFontSize),
                                                ),
                                              ),
                                            ],
                                          );
                                        } else
                                          return SizedBox();
                                      })
                                    ],
                                  ),
                                ),
                              )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                        Positioned(
                          top: -4.5.h,left: -2.w,
                          child: Container(
                            height: 20.h,
                            width: 30.w,
                            decoration: BoxDecoration(
                                color: gWhiteColor.withOpacity(0.3),
                                shape: BoxShape.circle),
                          ),
                        ),
                        Positioned(
                          top: 3.h,
                          left: 8.w,
                          child: ThumbnailView(
                            context: context,
                            imageUrl:  e.itemImage!,
                            height: 50,
                            width: 50,
                          ),
                          // ImageNetwork(
                          //   image: e.itemImage!,
                          //   height: 50,
                          //   width: 50,
                          //   duration: 1000,
                          //   curve: Curves.easeIn,
                          //   onPointer: true,
                          //   debugPrint: false,
                          //   fitAndroidIos: BoxFit.cover,
                          //   fitWeb: BoxFitWeb.contain,
                          //   borderRadius: BorderRadius.circular(100),
                          //   onError: const Image(image: AssetImage('assets/images/yoga_placeholder.png'),),
                          //   onTap: () {
                          //     debugPrint("©gabriel_patrick_souza");
                          //   },
                          // ),
                        ),
                      ],
                    );}
                  )
                  .toList(),
            ],
          ),
        ),
      );
    });
    return _data;
  }
}
