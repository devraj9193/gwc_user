import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../model/combined_meal_model/new_prep_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../../combined_meal_plan/day_tracker.dart';
import '../../combined_meal_plan/tracker_widgets/new_tracker_screen.dart';
import '../../combined_meal_plan/widgets/thumbnail_widget.dart';

class PrepPlan extends StatefulWidget {
  final ChildPrepModel prepPlanDetails;
  final int selectedDay;
  final int? totalDays;
  final String mealNote;

  /// this will be used when we came from start program screen
  final bool viewDay1Details;

  const PrepPlan({
    Key? key,
    required this.prepPlanDetails,
    this.selectedDay = 1,
    this.viewDay1Details = false,
    this.totalDays,
    required this.mealNote,
  }) : super(key: key);

  @override
  State<PrepPlan> createState() => _PrepPlanState();
}

class _PrepPlanState extends State<PrepPlan> with TickerProviderStateMixin {
  Offset checkedPositionOffset = const Offset(0, 0);
  Offset lastCheckOffset = const Offset(0, 0);
  Offset animationOffset = const Offset(0, 0);

  ChildPrepModel? _childPrepModel;
  Map<String, SubItems> slotNamesForTabs = {};

  String selectedSlot = "";
  String selectedItemName = "";

  int? presentDay;

  int? totalDays;

  @override
  void initState() {
    super.initState();
    if (widget.totalDays != null) {
      totalDays = widget.totalDays;
    }
    getPrepItemsAndStore(widget.prepPlanDetails, widget.mealNote);
    getInitialIndex(widget.mealNote);
  }

  int selectedIndex = 0;

  bool showPrepTrackerBtn = false;
  final _pref = AppConfig().preferences;
  late bool isPrepTrackerCompleted =
      _pref?.getBool(AppConfig.isPrepTrackerCompleted) ?? false;

  getInitialIndex(String mealNote) {
    // print("HOur : $selectedIndex ${DateTime.now().hour}");
    // print("HOur : $selectedIndex : ${DateTime.now().hour >= DateTime.now().hour}");
    if (DateTime.now().hour >= 0 && DateTime.now().hour <= 7) {
      print("Early Morning : ${DateTime.now().hour >= 7}");
      selectedIndex = 0;
    } else if (DateTime.now().hour >= 7 && DateTime.now().hour <= 10) {
      print("Breakfast : ${DateTime.now().hour <= 7}");
      selectedIndex = 1;
    } else if (DateTime.now().hour >= 10 && DateTime.now().hour <= 12) {
      print("Mid Day : ${DateTime.now().hour <= 10}");
      selectedIndex = 2;
    } else if (DateTime.now().hour > 12 && DateTime.now().hour <= 14) {
      print("Lunch : ${DateTime.now().hour <= 11}");
      selectedIndex = 3;
    } else if (DateTime.now().hour > 14 && DateTime.now().hour <= 18) {
      print("Evening : ${DateTime.now().hour <= 13}");
      selectedIndex = 4;
    } else if (DateTime.now().hour > 18 && DateTime.now().hour <= 21) {
      print("Dinner : ${DateTime.now().hour <= 18}");
      selectedIndex = 5;
    } else if (DateTime.now().hour > 21 && DateTime.now().hour <= 0) {
      print("Post Dinner : ${DateTime.now().hour <= 21}");

      if (totalDays != null && presentDay != null) {
        if (totalDays == presentDay) {
          showPrepTrackerBtn = true;
        }
      }
      selectedIndex = 6;
    }
    setState(() {
      selectedSlot = slotNamesForTabs.keys.elementAt(selectedIndex);
      selectedItemName = slotNamesForTabs[selectedSlot]!.subItems!.keys.first;
    });
    print("selectedSlot: $selectedSlot");
    print("selectedItemName: $selectedItemName");
  }

  void getPrepItemsAndStore(ChildPrepModel childPrepModel, String mealNote) {
    _childPrepModel = childPrepModel;

    print("prep--");
    print(_childPrepModel!.toJson());
    if (_childPrepModel != null) {
      slotNamesForTabs.addAll(_childPrepModel!.details!);

      print(slotNamesForTabs);

      print("meal note : $mealNote");

      if (mealNote == "null" || mealNote == "") {
      } else {
        Future.delayed(const Duration(seconds: 0)).then((value) {
          return showMoreBenefitsTextSheet(mealNote, isMealNote: true);
        });
      }

      if (slotNamesForTabs.isNotEmpty) {
        selectedIndex = 0;
        // selectedSlot = slotNamesForTabs.keys.first;
        // selectedItemName = slotNamesForTabs.values.first.subItems!.keys.first;
      }
      presentDay = _childPrepModel!.currentDay;
    }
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
                  (presentDay == 0)
                      ? Text(
                          'Your Prep will start from tomorrow',
                          style: TextStyle(
                              fontFamily: kFontMedium,
                              color: eUser().mainHeadingColor,
                              fontSize: 12.dp),
                        )
                      : RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: presentDay == null
                                    ? 'Day 1'
                                    : 'Day $presentDay',
                                style: TextStyle(
                                  height: 1.5,
                                  fontSize: 12.dp,
                                  fontFamily: kFontBold,
                                  color: gsecondaryColor,
                                ),
                              ),
                              TextSpan(
                                text: ' of Day $totalDays',
                                style: TextStyle(
                                  height: 1.5,
                                  fontSize: 12.dp,
                                  fontFamily: kFontBook,
                                  color: gBlackColor,
                                ),
                              ),
                            ],
                          ),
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
                    slotList.forEach((meal) {
                      mealsWithSubKey.add({"meal": meal, "subKey": subKey});
                    });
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
            if (showPrepTrackerBtn && !isPrepTrackerCompleted) btn()
          ],
        ),
              ),
      ),);
  }

  btn() {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => MealTrackerScreen(
                      phases: "1",
                      proceedProgramDayModel: SubmitMealPlanTrackerModel(
                        day: 1.toString(),
                      ),
                    )
                // const PrepratoryMealCompletedScreen(),
                ),
          );
        },
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 2.h),
          width: 60.w,
          height: 5.h,
          decoration: BoxDecoration(
            color: eUser().buttonColor,
            borderRadius: BorderRadius.circular(eUser().buttonBorderRadius),
            // border: Border.all(color: eUser().buttonBorderColor,
            //     width: eUser().buttonBorderWidth),
          ),
          child: Center(
            child: Text(
              'Prep Tracker',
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
