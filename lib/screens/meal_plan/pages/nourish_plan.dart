import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:gwc_customer_web/model/combined_meal_model/detox_nourish_model/child_nourish_model.dart';
import 'package:gwc_customer_web/screens/combined_meal_plan/tracker_widgets/new_tracker_screen.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'package:http/http.dart' as http;

import '../../../model/combined_meal_model/detox_nourish_model/child_detox_model.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../model/combined_meal_model/new_healing_model.dart';
import '../../../model/combined_meal_model/new_prep_model.dart';
import '../../../model/dashboard_model/get_program_model.dart';
import '../../../model/program_model/program_days_model/child_program_day.dart';
import '../../../repository/api_service.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../../combined_meal_plan/combined_meal_screen.dart';
import '../../combined_meal_plan/day_tracker.dart';
import '../../combined_meal_plan/widgets/thumbnail_widget.dart';

class NourishPlan extends StatefulWidget {
  /// getting this details from combinedmealplanscreen
  final ChildNourishModel prepPlanDetails;
  final String? totalDays;
  final int selectedDay;
  final String mealNote;

  /// this value if false by default
  /// if we come from start screen and clicked on view button
  /// than this will true
  final bool viewDay1Details;
  final String? trackerVideoLink;

  /// we r using this parameter to check whether post program started or not
  /// if there is a value than clap sheet not showing
  final String? postProgramStage;
  final NewHealingModel? healingModel;
  final GetProgramModel? getProgramModel;

  const NourishPlan({
    Key? key,
    required this.prepPlanDetails,
    this.selectedDay = 1,
    this.totalDays,
    this.trackerVideoLink,
    this.postProgramStage,
    this.viewDay1Details = false,
    this.healingModel,
    required this.mealNote,
    this.getProgramModel,
  }) : super(key: key);

  @override
  State<NourishPlan> createState() => _NourishPlanState();
}

class _NourishPlanState extends State<NourishPlan> {

  bool isPostProgramStarted = false;

  ChildNourishModel? _childPrepModel;
  Map<String, SubItems> slotNamesForTabs = {};

  int? presentDay;
  int? totalDays;
  List<Map<String, List<MealSlot>>> selectedTabs = [];

  String currentDayStatus = "0";
  String? previousDayStatus;

  @override
  void initState() {
    super.initState();
    getPrepItemsAndStore(
        widget.prepPlanDetails, widget.healingModel, widget.mealNote);
  }

  List<ChildProgramDayModel> listDetoxDay = [];
  bool? isDayCompleted;

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  bool symptomTrackerSheet = false;

  void getPrepItemsAndStore(ChildNourishModel childPrepModel,
      NewHealingModel? healingModel, String mealNote) {
    _childPrepModel = childPrepModel;
    print("Nourish--");
    print(_childPrepModel!.toJson());

    ChildDetoxModel? _chkDetoxPlan;
    List<ChildProgramDayModel> listDetoxDay = [];

    if (healingModel != null) {
      _chkDetoxPlan = healingModel.value!;
    }

    var healingPresentDay = int.tryParse(_chkDetoxPlan!.currentDay!) ?? 1;
    var healingNextDay = healingPresentDay + 1;
    var healingSelectedDay = healingPresentDay;

    print("healingPresentDay: $healingPresentDay");
    print("healingNextDay: $healingNextDay");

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
      if (int.parse(element.dayNumber!) == healingPresentDay) {
        isDayCompleted = element.isTrackerSubmitted == 1 ? true : false;
      }
    }

    if (_chkDetoxPlan.isHealingCompleted == "1") {
      for (int i = 0; i < healingPresentDay; i++) {
        if (listDetoxDay[i].isTrackerSubmitted == 0 &&
            i + 1 == healingSelectedDay) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            print("Healing Pop Up");
            setState(() {
              showPendingHealingPlan(listDetoxDay[i].dayNumber);
            });
          });
          break;
        }
      }
    }

    if (_childPrepModel != null) {
      final dataList = _childPrepModel?.data ?? {};

      totalDays = int.tryParse(widget.totalDays ?? "0") ?? -1;

      currentDayStatus = _childPrepModel?.currentDayStatus ?? '0';
      previousDayStatus = _childPrepModel?.previousDayStatus;

      isPostProgramStarted = _childPrepModel?.isPostProgramStarted == '0' ||
              _childPrepModel?.isPostProgramStarted == 'null'
          ? false
          : true;

      print("previousDayStatus: $previousDayStatus");
      print("currentDayStatus: $currentDayStatus");
      print(
          "Nourish started : ${widget.getProgramModel?.value?.nourishProgram}");

      print("meal note : $mealNote");

      if (mealNote == "null" || mealNote == "") {
      } else {
        Future.delayed(const Duration(seconds: 0)).then((value) {
          return showMoreBenefitsTextSheet(mealNote, isMealNote: true);
        });
      }

      if (_childPrepModel!.currentDay != null) {
        presentDay = int.tryParse(_childPrepModel!.currentDay!) ?? 1;
      }

      print("presentDay: $presentDay");

      if (_childPrepModel!.currentDay != null) {
        presentDay = int.tryParse(_childPrepModel!.currentDay!) ?? 1;
      }

      print("presentDay: $presentDay");

      slotNamesForTabs.addAll(dataList);

      print(slotNamesForTabs);
    }
    if (!widget.viewDay1Details) {
      if (!isPostProgramStarted) {
        if (previousDayStatus == "0") {
          if (previousDayStatus == "0") {
            Future.delayed(const Duration(seconds: 0)).then((value) {
              if (!symptomTrackerSheet) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => MealTrackerScreen(
                      phases: "4",
                      proceedProgramDayModel: SubmitMealPlanTrackerModel(
                        day: (presentDay! - 1).toString(),
                      ),
                      trackerVideoLink: widget.trackerVideoLink,
                    ),
                  ),
                );
              }
            });
          }
        }
      }
    }

    print("Nourish Started : ${widget.getProgramModel?.value?.nourishProgram}");

    if (widget.getProgramModel?.value?.nourishProgram == "1") {
      if (_childPrepModel != null) {
        if (_childPrepModel?.currentDay != "1") {
          if (_childPrepModel?.previousDayStatus != "1") {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              print("Nourish Pop Up");
              setState(() {
                showPendingNourishPopUp(
                  (presentDay! - 1).toString(),
                );
              });
            });
          }
        }
      }
    }
  }

  showPendingNourishPopUp(String? dayNumber, {bool? previousDay = false}) {
    return AppConfig().showSheet(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Center(
              child: Column(
                children: [
                  Text(
                    "It is key to complete your Nourish day tracker before moving on to the Post Program.",
                    style: TextStyle(
                        fontSize: subHeadingFont,
                        fontFamily: kFontBook,
                        height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 5.h,
                  ),
                  GestureDetector(
                    onTap: () {
                      Future.delayed(const Duration(seconds: 0)).then((value) {
                        if (!symptomTrackerSheet) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (ctx) => MealTrackerScreen(
                                phases: "4",
                                proceedProgramDayModel:
                                    SubmitMealPlanTrackerModel(
                                  day: dayNumber,
                                ),
                                trackerVideoLink: widget.trackerVideoLink,
                              ),
                            ),
                          );
                        }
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
                          'Fill Nourish Day $dayNumber',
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

  showPendingHealingPlan(String? dayNumber, {bool? previousDay = false}) {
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
                    "It is key to complete your Healing day tracker before moving on to the Nourish.",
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
                                const CombinedPrepMealTransScreen(
                              stage: 2,
                            ),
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
                          'Fill Healing Day $dayNumber',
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

    return SafeArea(
      child: Center(
        child: SizedBox(
          width: responsive.isMobile
              ? double.infinity
              : MediaQuery.of(context).size.width * 0.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding:
                    EdgeInsets.only(left: 3.w, top: 2.h, bottom: 0.h, right: 3.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nourish Phase',
                      style: TextStyle(
                          fontFamily: eUser().mainHeadingFont,
                          color: eUser().mainHeadingColor,
                          fontSize: eUser().mainHeadingFontSize),
                    ),
                    Row(
                      children: [
                        (widget.mealNote == "null" || widget.mealNote == "")
                            ? const SizedBox()
                            : GestureDetector(
                                onTap: () {
                                  print("meal note : ${widget.mealNote}");
                                  Future.delayed(const Duration(seconds: 0))
                                      .then((value) {
                                    return showMoreBenefitsTextSheet(
                                        widget.mealNote,
                                        isMealNote: true);
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 1.h, horizontal: 3.w),
                                  decoration: BoxDecoration(
                                    color: gsecondaryColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: gMainColor, width: 1),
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
                        SizedBox(width: 2.w),
                        widget.getProgramModel?.value?.nourishProgram == "1"
                            ? currentDayStatus == "1"
                                ? IntrinsicWidth(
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
                                                  color: gPrimaryColor,
                                                  shape: BoxShape.circle),
                                              child: Center(
                                                child: Icon(
                                                  Icons.done_outlined,
                                                  color: gWhiteColor,
                                                  size: 2.h,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                            Text(
                                              // "Day ${widget.day} Meal Plan",
                                              "Day $presentDay Submitted",
                                              style: TextStyle(
                                                  fontFamily:
                                                      eUser().mainHeadingFont,
                                                  color: gTextColor,
                                                  fontSize: 12.dp),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      print(
                                          "(presentDay).toString(): ${(presentDay).toString()}");
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (ctx) => MealTrackerScreen(
                                            phases: "4",
                                            proceedProgramDayModel:
                                                SubmitMealPlanTrackerModel(
                                              day: (presentDay == 0
                                                      ? 1
                                                      : presentDay)
                                                  .toString(),
                                            ),
                                            trackerVideoLink:
                                                widget.trackerVideoLink,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 1.h, horizontal: 3.w),
                                      decoration: BoxDecoration(
                                        color: gsecondaryColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: gMainColor, width: 1),
                                      ),
                                      child: Text(
                                        'Tracker',
                                        style: TextStyle(
                                          fontFamily: kFontMedium,
                                          color: gWhiteColor,
                                          fontSize: 13.dp,
                                        ),
                                      ),
                                    ),
                                  )
                            : const SizedBox(),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 3.w),
                child: Text(
                  (presentDay == 0)
                      ? 'Your Nourish will start from tomorrow'
                      : 'Day $presentDay of Day ${widget.totalDays}',
                  style: TextStyle(
                      fontFamily: kFontMedium,
                      color: eUser().mainHeadingColor,
                      fontSize: 12.dp),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  itemCount: slotNamesForTabs.length,
                  itemBuilder: (context, outerIndex) {
                    // Get the current key (heading)
                    String key = slotNamesForTabs.keys.elementAt(outerIndex);
                    SubItems mealNames = slotNamesForTabs[key]!;

                    // To track meals *with their subKey*
                    List<Map<String, dynamic>> mealsWithSubKey = [];

                    mealNames.subItems?.forEach((subKey, slotList) {
                      for (var meal in slotList) {
                        mealsWithSubKey.add({"meal": meal, "subKey": subKey});
                      }
                    });

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heading
                        Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: 1.h, horizontal: 3.w),
                          child: Text(
                            key.capitalize ?? '',
                            style: TextStyle(
                              fontFamily: kFontMedium,
                              color: gBlackColor,
                              fontSize: 17.dp,
                            ),
                          ),
                        ),
                        ...List.generate(mealsWithSubKey.length, (index) {
                          final meal = mealsWithSubKey[index]["meal"] as MealSlot;
                          final subKey =
                          mealsWithSubKey[index]["subKey"] as String;

                          final a = meal.recipeVideoUrl;
                          final file = a?.split(".").last;
                          String format = file.toString();

                          print("video : $format");
                          print("Item Thumbnail : ${meal.itemPhoto}");

                          String ben = (meal.benefits != "null" &&
                              meal.benefits!.isNotEmpty)
                              ? meal.benefits!.replaceAll(RegExp(r'[^\w\s]+'), '')
                              : '';

                          print("benefits : ${meal.name} ${ben.length}");

                          Widget mealWidget = Column(
                            children: [
                              Container(
                                height: 140,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 3.w, vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ThumbnailWidget(
                                      mealName: meal.mealTypeName,
                                      thumbnail: (meal.flavours != null &&
                                          meal.flavours!.isNotEmpty)
                                          ? meal.flavours!.first.thumbnail ??
                                          meal.itemPhoto
                                          : meal.itemPhoto,
                                      type: meal.mealTypeName,
                                      func: () {},
                                    ),
                                    SizedBox(width: 1.5.w),
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 1.5.h),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              (meal.flavours != null &&
                                                  meal.flavours!.isNotEmpty)
                                                  ? (meal.flavours!.first
                                                  .finalMealName ??
                                                  '')
                                                  : (meal.mealTypeName ==
                                                  "null" ||
                                                  meal.mealTypeName ==
                                                      "" ||
                                                  meal.mealTypeName
                                                      ?.toLowerCase() ==
                                                      "yoga")
                                                  ? (meal.name ?? '')
                                                  : (meal.mealTypeName ?? ''),
                                              style: TextStyle(
                                                fontSize: MealPlanConstants()
                                                    .mealNameFontSize,
                                                fontFamily: MealPlanConstants()
                                                    .mealNameFont,
                                                color: gHintTextColor,
                                              ),
                                            ),
                                            SizedBox(height: 1.5.h),
                                            meal.mealTypeName?.toLowerCase() !=
                                                "yoga"
                                                ? (meal.benefits != null &&
                                                meal.benefits!.isNotEmpty)
                                                ? RichText(
                                              textAlign: TextAlign.start,
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: (() {
                                                      final safeLength = ben.isNotEmpty
                                                          ? (ben.length * 0.208).toInt().clamp(1, ben.length)
                                                          : 0;

                                                      return ben.isNotEmpty
                                                          ? ben.substring(0, safeLength) + "..."
                                                          : "";
                                                    })(),
                                                    style: TextStyle(
                                                      height: 1.6,
                                                      fontFamily: kFontBook,
                                                      color: eUser().mainHeadingColor,
                                                      fontSize: bottomSheetSubHeadingSFontSize,
                                                    ),
                                                  ),
                                                  WidgetSpan(
                                                    child: InkWell(
                                                      mouseCursor: SystemMouseCursors.click,
                                                      onTap: () {
                                                        showMoreBenefitsTextSheet(meal.benefits ?? '');
                                                      },
                                                      child: Text(
                                                        "read more",
                                                        style: TextStyle(
                                                          height: 1.6,
                                                          fontFamily: kFontBook,
                                                          color: gsecondaryColor,
                                                          fontSize: bottomSheetSubHeadingSFontSize,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              textScaler: const TextScaler.linear(0.85),
                                            )
                                                : const SizedBox()
                                                : const SizedBox(),
                                            SizedBox(height: 0.5.h),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );

                          bool currentIsYoga =
                          (meal.mealTypeName?.toLowerCase() == "yoga");

                          bool showSeparator = false;
                          bool showSubKeyDivider = false;

                          if (index < mealsWithSubKey.length - 1) {
                            final nextMeal =
                            mealsWithSubKey[index + 1]["meal"] as MealSlot;
                            final nextSubKey =
                            mealsWithSubKey[index + 1]["subKey"] as String;
                            bool nextIsYoga =
                            (nextMeal.mealTypeName?.toLowerCase() == "yoga");

                            // Show '---- or ----' only if same subKey and neither yoga
                            if (subKey == nextSubKey &&
                                !currentIsYoga &&
                                !nextIsYoga) {
                              showSeparator = true;
                            }

                            // Show padded divider only after last item of subKey group
                            if (subKey != nextSubKey) {
                              showSubKeyDivider = true;
                            }
                          } else {
                            // Last item overall also gets padded divider (to close last subKey group)
                            showSubKeyDivider = true;
                          }

                          List<Widget> children = [mealWidget];

                          if (showSeparator) {
                            children.add(Center(
                              child: Text(
                                "---- OR ----",
                                style: TextStyle(
                                  fontSize: 15.dp,
                                  fontFamily: fontMedium,
                                  color: gsecondaryColor,
                                ),
                              ),
                            ));
                          }

                          // lastSubKeyOfCurrentKey from your code
                          String lastSubKeyOfCurrentKey = "";
                          if (mealNames.subItems != null &&
                              mealNames.subItems!.isNotEmpty) {
                            lastSubKeyOfCurrentKey =
                                mealNames.subItems!.keys.last;
                          }

                          if (showSubKeyDivider) {
                            if (subKey != lastSubKeyOfCurrentKey) {
                              // Add horizontal padded divider only if not last subKey
                              children.add(Padding(
                                padding: EdgeInsets.symmetric(horizontal: responsive.isMobile
                                    ? 30.w : 20.w),
                                child: const Divider(
                                  color: gsecondaryColor,
                                ),
                              ));
                            }
                          }

                          return Column(children: children);
                        }),
                        const Divider(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
}
