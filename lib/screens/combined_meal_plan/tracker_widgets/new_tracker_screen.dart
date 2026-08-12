import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/screens/combined_meal_plan/tracker_widgets/video_widget.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../controllers/providers/meal_plan_providers.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/error_model.dart';
import '../../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/widgets.dart';
import '../../dashboard_screen.dart';
import '../../evalution_form/check_box_settings.dart';
import '../combined_meal_screen.dart';
import 'chief_question_page.dart';
import 'option_selection_widget.dart';
import 'crop_image_widget.dart';
import 'package:http/http.dart' as http;

class NewTrackerScreen extends StatefulWidget {
  final String? trackerVideoLink;

  /// this parameter is used to go back to dashboard
  /// if its true we r navigating back 2 times
  final bool isPreviousDaySheet;

  final SubmitMealPlanTrackerModel? proceedProgramDayModel;

  /// from is used for maintaining api url for meal and transition
  final String? phases;

  const NewTrackerScreen({
    Key? key,
    this.proceedProgramDayModel,
    this.trackerVideoLink,
    this.isPreviousDaySheet = false,
    this.phases,
  }) : super(key: key);

  @override
  State<NewTrackerScreen> createState() => _NewTrackerScreenState();
}

class _NewTrackerScreenState extends State<NewTrackerScreen> {
  final _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<MealPlanProvider>(context, listen: false);

    Future.microtask(() async {
      await provider.getQAList();
      await provider.loadFormData();
    });
  }

  void goToNextPageIfValid(bool condition, String errorMessage) {
    if (!condition) {
      AppConfig().showSnackbar(context, errorMessage, isError: true);
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mealProvider = Provider.of<MealPlanProvider>(context);
    final phase = widget.phases;
    final currentQuestionList = getQuestionList(phase.toString(), mealProvider);

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 1.h),
                buildAppBar(() => Navigator.pop(context)),
                VideoCardWidget(videoUrl: widget.trackerVideoLink ?? ''),
                Expanded(
                  child: mealProvider.isLoading(MealLoading.getQA)
                      ? Center(child: buildCircularIndicator())
                      : PageView.builder(
                    padEnds: false,
                    itemCount: currentQuestionList.length,
                    physics: const NeverScrollableScrollPhysics(),
                    controller: _pageController,
                    onPageChanged: (page) => setState(() {
                      mealProvider.currentIndex = page;
                    }),
                    itemBuilder: (_, index) => currentQuestionList[index],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> getQuestionList(String phase, MealPlanProvider provider) {
    final showChief = provider.chiefQAList.isNotEmpty;
    final commonPages = [
      page1(provider),
      page2(provider),
      page3(provider, isPrep: phase == "1"),
      page4(provider),
    ];

    List<Widget> questionList = [];

    if (showChief && (phase == "1" || phase == "3" || phase == "4")) {
      questionList.add(ChiefQuestionPage(
        phases: phase,
        proceedProgramDayModel: widget.proceedProgramDayModel,
        controller: _pageController,
      ));
    }

    switch (phase) {
      case "1":
        questionList.addAll(commonPages);
        break;
      case "2":
        questionList.addAll([...commonPages, page5(provider), page6(provider), page7(provider)]);
        break;
      case "3":
        questionList.addAll([...commonPages, page5(provider), page6(provider), page7(provider)]);
        break;
      case "4":
        questionList.addAll([
          ...commonPages,
          page7(provider),
        ]);
        break;
    }

    questionList.add(finalPage(provider));
    return questionList;
  }

  void goToPreviousPage() {
    if (_pageController.page != null && _pageController.page! > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    }
  }

  buildMainPage({Widget? child, String? btnTitle, VoidCallback? func}) {
    final bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    final provider = Provider.of<MealPlanProvider>(context, listen: false);

    return Stack(
      children: [
        SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
              child: child,
            ),
          ),
        ),

        if (!isKeyboardOpen)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: EdgeInsets.only(bottom: 2.h, left: 3.w, right: 3.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// 🔙 PREVIOUS BUTTON (hide on first page)
                  if (provider.currentIndex > 0)
                    ButtonWidget(
                      onPressed: goToPreviousPage,
                      text: "Prev",
                      isLoading: false,
                    )
                  else
                    const SizedBox(), // empty space

                  /// ➡ NEXT BUTTON
                  ButtonWidget(
                    onPressed: func ?? () {},
                    text: btnTitle ?? '',
                    isLoading: false,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget page1(MealPlanProvider provider) {
    return buildMainPage(
      child: Column(
        children: [
          qusPage1(provider),
          qusPage2(provider),
        ],
      ),
      btnTitle: "Next",
      func: () {
        goToNextPageIfValid(
          provider.followYourMealPlan.isNotEmpty &&
              provider.yogaModules.isNotEmpty &&
              provider.sleep.isNotEmpty,
          provider.followYourMealPlan.isEmpty
              ? "Please Select Follow your Meal Plan"
              : provider.yogaModules.isEmpty
                  ? "Please Select your Yoga modules"
                  : "Please Select Sleep",
        );
      },
    );
  }

  Widget page2(MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return Column(
          children: [
            buildLabelTextFields(
              "Stool formation",
              fontSize: questionFont,
              questionSub: true,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Image(
                image: const AssetImage("assets/images/stool_image.png"),
                fit: BoxFit.fill,
                height: 35.h,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
              child: Wrap(
                children: provider.stoolInfoList
                    .map(
                      (e) => OptionSelectionWidget(
                    func: () {
                      setstate(() {
                        provider.stoolInfo = e;
                        print("Radio Button : ${provider.stoolInfo}");
                      });
                    },
                    title: e,
                    isSelected: provider.stoolInfo == e,
                    buttonWidth:
                    MediaQuery.of(context).size.shortestSide > 600
                        ? 25.w
                        : 60.w,
                    buttonColor: provider.stoolInfo == e
                        ? ((e == "Watery, entirely liquid" ||
                        e == "Did not have motions today")
                        ? gsecondaryColor
                        .withOpacity(0.6) // Green for the first item
                        : newDashboardGreenButtonColor.withOpacity(
                        0.6)) // Red for other selected items
                        : gWhiteColor,
                    // stoolInfo == e
                    //     ? newDashboardGreenButtonColor.withOpacity(0.6)
                    //     : gWhiteColor,
                    borderColor: provider.stoolInfo == e
                        ? Colors.transparent
                        : newDashboardGreenButtonColor,
                    textColor:
                    provider.stoolInfo == e ? gWhiteColor : gBlackColor,
                  ),
                )
                    .toList(),
              ),
            ),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        goToNextPageIfValid(
          provider.stoolInfo.isNotEmpty,
          "Please Select Stool formation",
        );
      },
    );
  }

  Widget page3(MealPlanProvider provider, {bool isPrep = false}) {
    return buildMainPage(
      child: Column(
        children: [
          isPrep ? prepQusPage(provider) : qusPage4(provider),
          qusPage9(provider),
        ],
      ),
      btnTitle: "Next",
      func: () {
        // CASE 1: If chiefQAList is present → validate prepQusPage + qusPage9
        if (isPrep) {
          if (provider.symptomsStopping.isEmpty) {
            return goToNextPageIfValid(false, "Please Select Symptom Stopping");
          }
        }

        // CASE 2: If chiefQAList is empty → validate qusPage4 + qusPage9
        if (!isPrep) {
          if (provider.generalHealth.isEmpty) {
            return goToNextPageIfValid(
                false, "Please Select your General Health");
          }
          if (provider.compareToYesterday.isEmpty) {
            return goToNextPageIfValid(
                false, "Please Select Comparison with Yesterday");
          }
        }

        // COMMON: Validate qusPage9
        if (provider.selectedAnyMedicines.isEmpty) {
          return goToNextPageIfValid(
              false, "Please select if you had any medication");
        }
        if (provider.selectedAnyMedicines == "Yes" &&
            provider.anyMedicinesController.text.trim().isEmpty) {
          return goToNextPageIfValid(false, "Please enter medication details");
        }

        // If all valid
        goToNextPageIfValid(true, ""); // Will just move to next page
      },
    );
  }

  Widget page4(MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildLabelTextFields("PART 1: SYMPTOMS", fontSize: headingFont),
            SizedBox(height: 1.5.h),
            buildSymptomBlock(
              provider: provider,
              label: "Dizziness",
              options: provider.symptomsBelowList,
              selectedValue: provider.dizziness,
              onSelected: (val) => setState(() => provider.dizziness = val),
            ),
            buildSymptomBlock(
              provider: provider,
              label: "Vomiting",
              options: provider.vomitingLooseMotionList,
              selectedValue: provider.vomiting,
              onSelected: (val) => setState(() => provider.vomiting = val),
            ),
            buildSymptomBlock(
              provider: provider,
              label: "Loose Motion",
              options: provider.vomitingLooseMotionList,
              selectedValue: provider.looseMotion,
              onSelected: (val) => setState(() => provider.looseMotion = val),
            ),
            // buildSymptomBlock(
            //   provider: provider,
            //   label: "Did not have motions today",
            //   // "No Evacuation",
            //   options: provider.noEvacuationList,
            //   selectedValue: provider.noEvacuation,
            //   onSelected: (val) => setState(() => provider.noEvacuation = val),
            // ),
            buildSymptomBlock(
              provider: provider,
              label: "Headache",
              options: provider.symptomsBelowList,
              selectedValue: provider.headache,
              onSelected: (val) => setState(() => provider.headache = val),
            ),
            buildSymptomBlock(
              provider: provider,
              label: "Anxiety/Panic Attacks",
              options: provider.symptomsBelowList,
              selectedValue: provider.anxiety,
              onSelected: (val) => setState(() => provider.anxiety = val),
            ),
            SizedBox(height: 3.h),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        if (provider.dizziness.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Dizziness");
        }
        if (provider.vomiting.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Vomiting");
        }
        if (provider.looseMotion.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Loose Motion");
        }
        // if (provider.noEvacuation.isEmpty) {
        //   return goToNextPageIfValid(false, "Please Select No Evacuation");
        // }
        if (provider.headache.isEmpty) {
          return goToNextPageIfValid(false, "Please Select Headache");
        }
        if (provider.anxiety.isEmpty) {
          return goToNextPageIfValid(
              false, "Please Select Anxiety/Panic attacks");
        }

        // All valid
        goToNextPageIfValid(true, "");
      },
    );
  }

  /// detox and healing questions
  Widget page5(MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            buildLabelTextFields(
              "PART 2: SYMPTOMS",
              fontSize: questionFont,
            ),
            SizedBox(height: 1.h),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: provider.symptomsPart2CheckBox
                      .map((e) =>
                          buildHealthCheckBox(e, "2", setstate, provider))
                      .toList(),
                ),
              ),
            ),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.symptomsPart2CheckBox
            .any((e) => provider.selectedSymptomsPart2.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one Part 2 symptom",
        );
      },
    );
  }

  /// detox and healing questions
  Widget page6(MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return Column(
          children: [
            buildLabelTextFields(
              "PART 3: SYMPTOMS",
              fontSize: questionFont,
            ),
            SizedBox(height: 1.h),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: provider.symptomsPart3CheckBox
                      .map((e) =>
                          buildHealthCheckBox(e, "3", setstate, provider))
                      .toList(),
                ),
              ),
            ),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.symptomsPart3CheckBox
            .any((e) => provider.selectedSymptomsPart3.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one Part 3 symptom",
        );
      },
    );
  }

  /// detox, healing and nourish questions
  Widget page7(MealPlanProvider provider) {
    return buildMainPage(
      child: StatefulBuilder(builder: (_, setstate) {
        return Column(
          children: [
            buildLabelTextFields(
              widget.phases == "2"
                  ? "Detox Signs"
                  : widget.phases == "3"
                      ? "Healing Signs"
                      : "Nourish Signs",
              fontSize: questionFont,
            ),
            SizedBox(height: 1.h),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: provider.nourishSignsCheckBox
                      .map((e) =>
                          buildHealthCheckBox(e, "1", setstate, provider))
                      .toList(),
                ),
              ),
            ),
          ],
        );
      }),
      btnTitle: "Next",
      func: () {
        final isAnySelected = provider.nourishSignsCheckBox
            .any((e) => provider.selectedNourishSigns.contains(e.title));
        goToNextPageIfValid(
          isAnySelected,
          "Please select at least one sign",
        );
      },
    );
  }

  Widget finalPage(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "Tongue Picture -",
            fontSize: questionFont,
          ),
          SizedBox(height: 4.h),
          imagePath == null
              ? GestureDetector(
                  onTap: () async {
                    // pickFromFile(setState, isMandatory: true);
                    showChooserSheet(setstate, isMandatory: true);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                          color: gHintTextColor.withOpacity(0.3), width: 1),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.file_upload_outlined,
                          color: gsecondaryColor,
                          size: 2.5.h,
                        ),
                        const SizedBox(
                          width: 4,
                        ),
                        Text(
                          'Add File',
                          style: TextStyle(
                            fontSize: 10.dp,
                            color: gsecondaryColor,
                            fontFamily: "GothamMedium",
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Container(
                      // padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          imagePath!,
                          height: 25.h,
                          width: 35.w,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: ButtonWidget(
                        text: "Submit",
                        onPressed: provider.isLoading(MealLoading.submitTracker)
                            ? () {}
                            : () {
                                // if (imagePath == null) {
                                //   AppConfig().showSnackbar(context, "Please Choose File", isError: true);
                                //   return;
                                // }

                                final m = buildDataMap(
                                    widget.phases.toString(), provider);
                                print("Map: $m");

                                proceed(
                                  buildSubmitModel(
                                      widget.phases.toString(), provider),
                                  setstate,
                                );
                              },
                        isLoading: provider.isLoading(MealLoading.submitTracker),
                        // buttonWidth:
                        //     MediaQuery.of(context).size.shortestSide < 600
                        //         ? 20.w
                        //         : 8.w,
                        radius: 10,
                      ),
                    ),
                    SizedBox(height: 1.h),
                  ],
                ),
        ],
      );
    });
  }

  /// page1 questions
  qusPage1(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "Did you follow your Meal plan?",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: provider.mealPlanList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.followYourMealPlan = e;
                          print(
                              "Radio Button : ${provider.followYourMealPlan}");
                        });
                      },
                      title: e,
                      isSelected: provider.followYourMealPlan == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide < 600
                              ? 22.w
                              : 12.w,
                      buttonColor: e == "No I missed"
                          ? provider.followYourMealPlan == "No I missed"
                              ? gsecondaryColor.withOpacity(0.6)
                              : gsecondaryColor.withOpacity(0.2)
                          : provider.followYourMealPlan == "Yes I followed"
                              ? newDashboardGreenButtonColor.withOpacity(0.7)
                              : newDashboardGreenButtonColor.withOpacity(0.4),
                      borderColor: e == "No I missed"
                          ? provider.followYourMealPlan == "No I missed"
                              ? gsecondaryColor
                              : gsecondaryColor.withOpacity(0)
                          : provider.followYourMealPlan == "Yes I followed"
                              ? newDashboardGreenButtonColor
                              : newDashboardGreenButtonColor.withOpacity(0),
                      textColor: e == "No I missed"
                          ? provider.followYourMealPlan == "No I missed"
                              ? gWhiteColor
                              : gsecondaryColor
                          : provider.followYourMealPlan == "Yes I followed"
                              ? gWhiteColor
                              : gPrimaryColor,
                    ),
                  )
                  .toList(),
            ),
          ),
          provider.followYourMealPlan == "No I missed"
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                  ),
                  child: Column(
                    children: [
                      buildLabelTextField(
                          "If you missed anything in the Meal plan, Please let us know what it is?",
                          fontSize: questionFont),
                      buildTextFormField(
                          provider.missedAnythingMealPlanController,
                          "'Please Enter Meal Plan';")
                    ],
                  ),
                )
              : const SizedBox(),
          buildLabelTextFields(
            "Did you follow your yoga modules (move, calm and DRT)",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
                children: provider.yogaList
                    .map(
                      (e) => OptionSelectionWidget(
                        func: () {
                          setstate(() {
                            provider.yogaModules = e;

                            print("Radio Button : ${provider.yogaModules}");
                          });
                        },
                        title: e,
                        isSelected: provider.yogaModules == e,
                        buttonWidth:
                            MediaQuery.of(context).size.shortestSide < 600
                                ? 22.w
                                : 12.w,
                        buttonColor: e == "No"
                            ? provider.yogaModules == "No"
                                ? gsecondaryColor.withOpacity(0.6)
                                : gsecondaryColor.withOpacity(0.2)
                            : provider.yogaModules == "Yes"
                                ? newDashboardGreenButtonColor.withOpacity(0.7)
                                : newDashboardGreenButtonColor.withOpacity(0.4),
                        borderColor: e == "No"
                            ? provider.yogaModules == "No"
                                ? gsecondaryColor
                                : gsecondaryColor.withOpacity(0)
                            : provider.yogaModules == "Yes"
                                ? newDashboardGreenButtonColor
                                : newDashboardGreenButtonColor.withOpacity(0),
                        textColor: e == "No"
                            ? provider.yogaModules == "No"
                                ? gWhiteColor
                                : gsecondaryColor
                            : provider.yogaModules == "Yes"
                                ? gWhiteColor
                                : gPrimaryColor,
                      ),
                    )
                    .toList()),
          ),
          provider.yogaModules == "No"
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6.w,
                  ),
                  child: Column(
                    children: [
                      buildLabelTextField(
                          "If you missed anything in the yoga plan, Please let us know what it is?",
                          fontSize: questionFont),
                      buildTextFormField(
                          provider.missedAnythingYogaPlanController,
                          "'Please Enter Yoga Plan';")
                    ],
                  ),
                )
              : const SizedBox(),
        ],
      );
    });
  }

  qusPage2(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "How was your sleep?",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              children: provider.sleepList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.sleep = e;

                          print("Radio Button : ${provider.sleep}");
                        });
                      },
                      title: e,
                      isSelected: provider.sleep == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 25.w
                              : 60.w,
                      buttonColor: provider.sleep == e
                          ? (e == "Sound sleep / uninterrupted sleep"
                              ? newDashboardGreenButtonColor
                                  .withOpacity(0.6) // Green for the first item
                              : gsecondaryColor.withOpacity(
                                  0.6)) // Red for other selected items
                          : gWhiteColor, // Default white color
                      borderColor: provider.sleep == e
                          ? Colors.transparent // Red for other selected items
                          : newDashboardGreenButtonColor,
                      textColor:
                          provider.sleep == e ? gWhiteColor : gBlackColor,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }
  ///

  /// page2 questions
  qusPage4(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "How is your general health today?",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: provider.generalHealthList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.generalHealth = e;

                          print("Radio Button : ${provider.generalHealth}");
                        });
                      },
                      title: e,
                      isSelected: provider.generalHealth == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 8.w
                              : 18.w,
                      buttonColor: provider.generalHealth == e
                          ? ((e == "Fair" || e == "Poor")
                              ? gsecondaryColor
                                  .withOpacity(0.6) // Green for the first item
                              : newDashboardGreenButtonColor.withOpacity(
                                  0.6)) // Red for other selected items
                          : gWhiteColor,
                      borderColor: provider.generalHealth == e
                          ? Colors.transparent
                          : newDashboardGreenButtonColor,
                      textColor: provider.generalHealth == e
                          ? gWhiteColor
                          : gBlackColor,
                    ),
                  )
                  .toList(),
            ),
          ),
          buildLabelTextFields(
            "How Does this compare to yesterday",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: provider.compareToYesterdayList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.compareToYesterday = e;
                          print(
                              "Radio Button : ${provider.compareToYesterday}");
                        });
                      },
                      title: e,
                      isSelected: provider.compareToYesterday == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 10.w
                              : 20.w,
                      buttonColor: provider.compareToYesterday == e
                          ? ((e == "Worse" || e == "Much Worse")
                              ? gsecondaryColor
                                  .withOpacity(0.6) // Green for the first item
                              : newDashboardGreenButtonColor.withOpacity(
                                  0.6)) // Red for other selected items
                          : gWhiteColor,
                      borderColor: provider.compareToYesterday == e
                          ? Colors.transparent
                          : newDashboardGreenButtonColor,
                      textColor: provider.compareToYesterday == e
                          ? gWhiteColor
                          : gBlackColor,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }

  qusPage9(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "Please do let us know if there are any additional concerns you may have besides the symptoms previously mentioned.",
            fontSize: questionFont,
          ),
          buildTextFormField(provider.additionalConcernsController,
              "Please Enter any additional concerns"),
          buildLabelTextFields(
            "Have you had a medical exam or taken any medications during the program?",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              children: provider.yogaList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.selectedAnyMedicines = e;
                          print(
                              "Radio Button : ${provider.selectedAnyMedicines}");
                        });
                      },
                      title: e,
                      isSelected: provider.selectedAnyMedicines == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 8.w
                              : 12.w,
                      buttonColor: e == "No"
                          ? provider.selectedAnyMedicines == "No"
                              ? gsecondaryColor.withOpacity(0.6)
                              : gsecondaryColor.withOpacity(0.2)
                          : provider.selectedAnyMedicines == "Yes"
                              ? newDashboardGreenButtonColor.withOpacity(0.7)
                              : newDashboardGreenButtonColor.withOpacity(0.4),
                      borderColor: e == "No"
                          ? provider.selectedAnyMedicines == "No"
                              ? gsecondaryColor
                              : gsecondaryColor.withOpacity(0)
                          : provider.selectedAnyMedicines == "Yes"
                              ? newDashboardGreenButtonColor
                              : newDashboardGreenButtonColor.withOpacity(0),
                      textColor: e == "No"
                          ? provider.selectedAnyMedicines == "No"
                              ? gWhiteColor
                              : gsecondaryColor
                          : provider.selectedAnyMedicines == "Yes"
                              ? gWhiteColor
                              : gPrimaryColor,
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 3.h),
          provider.selectedAnyMedicines == "Yes"
              ? Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6.w,
                  ),
                  child: Column(
                    children: [
                      buildLabelTextField(
                          "If you had a medical exam or taken any medications during the program, Please let us know what it is?",
                          fontSize: questionFont),
                      buildTextFormField(provider.anyMedicinesController,
                          "'Please Enter any medications';")
                    ],
                  ),
                )
              : const SizedBox(),
        ],
      );
    });
  }

  prepQusPage(MealPlanProvider provider) {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "Did you have any symptoms because of stopping tea/coffee/smoke/alcohol.",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              children: provider.yogaList
                  .map(
                    (e) => OptionSelectionWidget(
                      func: () {
                        setstate(() {
                          provider.symptomsStopping = e;

                          print("Radio Button : ${provider.symptomsStopping}");
                        });
                      },
                      title: e,
                      isSelected: provider.symptomsStopping == e,
                      buttonWidth:
                          MediaQuery.of(context).size.shortestSide > 600
                              ? 8.w
                              : 12.w,
                      buttonColor: e == "No"
                          ? provider.symptomsStopping == "No"
                              ? gsecondaryColor.withOpacity(0.6)
                              : gsecondaryColor.withOpacity(0.2)
                          : provider.symptomsStopping == "Yes"
                              ? newDashboardGreenButtonColor.withOpacity(0.7)
                              : newDashboardGreenButtonColor.withOpacity(0.4),
                      borderColor: e == "No"
                          ? provider.symptomsStopping == "No"
                              ? gsecondaryColor
                              : gsecondaryColor.withOpacity(0)
                          : provider.symptomsStopping == "Yes"
                              ? newDashboardGreenButtonColor
                              : newDashboardGreenButtonColor.withOpacity(0),
                      textColor: e == "No"
                          ? provider.symptomsStopping == "No"
                              ? gWhiteColor
                              : gsecondaryColor
                          : provider.symptomsStopping == "Yes"
                              ? gWhiteColor
                              : gPrimaryColor,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }
  ///

  ///final page
  showChooserSheet(Function setstate, {bool isMandatory = false}) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        context: context,
        enableDrag: false,
        builder: (ctx) {
          return Wrap(
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topRight: Radius.circular(20),
                      topLeft: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 2, vertical: 4),
                      child: const Text('Choose File Source'),
                      decoration: const BoxDecoration(
                          border: Border(
                        bottom: BorderSide(
                          color: gHintTextColor,
                          width: 3.0,
                        ),
                      )),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                            onPressed: () {
                              _pickImage(ImageSource.camera, setstate);
                              // getImageFromCamera(setstate,
                              //     isMandatory: isMandatory);
                              Navigator.pop(context);
                            },
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.camera_enhance_outlined,
                                  color: gMainColor,
                                ),
                                Text('Camera'),
                              ],
                            )),
                        Container(
                          width: 5,
                          height: 10,
                          decoration: const BoxDecoration(
                              border: Border(
                            right: BorderSide(
                              color: gHintTextColor,
                              width: 1,
                            ),
                          )),
                        ),
                        TextButton(
                            onPressed: () {
                              _pickImage(ImageSource.gallery, setstate);
                              // pickFromFile(setstate, isMandatory: isMandatory);
                              Navigator.pop(context);
                            },
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.insert_drive_file,
                                  color: gMainColor,
                                ),
                                Text('File'),
                              ],
                            ))
                      ],
                    ),
                    SizedBox(height: 3.h),
                  ],
                ),
              )
            ],
          );
        });
  }

  Uint8List? croppedImage;
  String? imagePath;
  final ImagePicker _picker = ImagePicker();

  // Pick an image from the gallery
  Future<void> _pickImage(
    ImageSource source,
    Function setstate,
  ) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      await _cropImage(pickedFile, setstate);
    }
  }

  Future<void> _cropImage(XFile imageFile, Function setstate) async {
    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      aspectRatio:
          const CropAspectRatio(ratioX: 40, ratioY: 40), // Custom aspect ratio
      uiSettings: [
        WebUiSettings(
          context: context,
          customDialogBuilder: (cropper, initCropper, crop, rotate, scale) {
            return CropperDialog(
              cropper: cropper,
              initCropper: initCropper,
              crop: crop,
              rotate: rotate,
              scale: scale,
            );
          },
        )
      ],
    );

    print("Image : $croppedFile");
    print("Image : $kIsWeb");

    if (croppedFile != null) {
      // Read the cropped image as bytes
      final Uint8List croppedImageBytes =
          await getUint8ListFromUrl(croppedFile.path);

      print("Compressed Image Size: ${croppedImageBytes.lengthInBytes} bytes");

      // Compress the cropped image
      // final compressedImage = await compressImageToBelow1MB(croppedImageBytes);

      setstate(() {
        croppedImage = croppedImageBytes;
        imagePath = croppedFile.path;
      });
      //
      print("Compressed Image Size: ${croppedImage?.lengthInBytes} bytes");
    }
  }

  Future<Uint8List> getUint8ListFromUrl(String url) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Return the bytes from the response body
        return response.bodyBytes;
      } else {
        throw Exception('Failed to load image');
      }
    } catch (e) {
      throw Exception('Error fetching image: $e');
    }
  }

  ///

  /// checkbox
  Widget buildHealthCheckBox(
    CheckBoxSettings healthCheckBox,
    String from,
    Function setstate,
    MealPlanProvider provider,
  ) {
    return CheckboxListTile(
      visualDensity: const VisualDensity(vertical: -3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
      controlAffinity: ListTileControlAffinity.leading,
      title: Transform.translate(
        offset: const Offset(-10, 0),
        child: Text(
          healthCheckBox.title.toString(),
          style: buildTextStyle(
            color: healthCheckBox.value == true ? gBlackColor : gHintTextColor,
            fontFamily: healthCheckBox.value == true ? kFontMedium : kFontBook,
          ),
        ),
      ),
      dense: true,
      activeColor: gsecondaryColor,
      value: healthCheckBox.value,
      onChanged: (v) {
        if (from == '1') {
          // Nourish Signs
          final lastTitle = provider.nourishSignsCheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearNourishSigns();
              if (v == true) {
                provider.addNourishSign(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
          } else {
            if (provider.selectedNourishSigns.contains(lastTitle)) {
              setstate(() {
                provider.removeNourishSign(lastTitle ?? '');
                provider.nourishSignsCheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addNourishSign(healthCheckBox.title!);
              } else {
                provider.removeNourishSign(healthCheckBox.title!);
              }
              healthCheckBox.value = v;
            });
          }
        } else if (from == '2') {
          // Symptoms Part 2
          final lastTitle = provider.symptomsPart2CheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearSymptomsPart2();
              if (v == true) {
                provider.addSymptomsPart2(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
          } else {
            if (provider.selectedSymptomsPart2.contains(lastTitle)) {
              setstate(() {
                provider.removeSymptomsPart2(lastTitle ?? '');
                provider.symptomsPart2CheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addSymptomsPart2(healthCheckBox.title!);
              } else {
                provider.removeSymptomsPart2(healthCheckBox.title!);
              }
              healthCheckBox.value = v;
            });
          }
        } else if (from == '3') {
          // Symptoms Part 3
          final lastTitle = provider.symptomsPart3CheckBox.last.title;
          if (healthCheckBox.title == lastTitle) {
            setstate(() {
              provider.clearSymptomsPart3();
              if (v == true) {
                provider.addSymptomsPart3(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
          } else {
            if (provider.selectedSymptomsPart3.contains(lastTitle)) {
              setstate(() {
                provider.removeSymptomsPart3(lastTitle ?? '');
                provider.symptomsPart3CheckBox.last.value = false;
              });
            }
            setstate(() {
              if (v == true) {
                provider.addSymptomsPart3(healthCheckBox.title!);
              } else {
                provider.removeSymptomsPart3(healthCheckBox.title!);
              }
              healthCheckBox.value = v;
            });
          }
        }
      },
    );
  }

  buildTextFormField(TextEditingController controller, String validText,
      {bool isNum = false}) {
    return Container(
      height: 10.h,
      width: MediaQuery.of(context).size.shortestSide > 600
          ? 50.w
          : double.maxFinite,
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      margin: EdgeInsets.only(left: 0.w, right: 0.w, top: 2.h, bottom: 3.h),
      decoration: BoxDecoration(
        color: gBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        // border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 3,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        cursorColor: gsecondaryColor,
        maxLength: isNum ? 2 : null,
        validator: (value) {
          if (value!.isEmpty) {
            return validText;
          } else {
            return null;
          }
        },
        decoration: InputDecoration(
          hintText: "Your Answer",
          border: InputBorder.none,
          hintStyle: TextStyle(
            fontFamily: kFontBook,
            color: gGreyColor,
            fontSize: 12.dp,
          ),
          counterText: "",
        ),
        textInputAction: TextInputAction.next,
        textAlign: TextAlign.start,
        inputFormatters:
            isNum ? [FilteringTextInputFormatter.digitsOnly] : null,
        keyboardType: isNum ? TextInputType.number : TextInputType.name,
      ),
    );
  }

  Widget buildSymptomBlock({
    required MealPlanProvider provider,
    required String label,
    required List<String> options,
    required String selectedValue,
    required void Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildLabelTextField(label, fontSize: questionFont),
        Padding(
          padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: options.map((e) {
              final isSelected = selectedValue == e;
              final isNone = e == "None";

              return OptionSelectionWidget(
                func: () => onSelected(e),
                title: e,
                isSelected: isSelected,
                buttonWidth:
                    MediaQuery.of(context).size.shortestSide < 600 ? 20.w : 8.w,
                buttonColor: isSelected
                    ? (isNone
                        ? newDashboardGreenButtonColor.withOpacity(0.6)
                        : gsecondaryColor.withOpacity(0.6))
                    : gWhiteColor,
                borderColor: isSelected
                    ? Colors.transparent
                    : newDashboardGreenButtonColor,
                textColor: isSelected ? gWhiteColor : gBlackColor,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  ///submit func
  Map<String, String> buildDataMap(String phase, MealPlanProvider provider) {
    final common = {
      "any_medications": provider.selectedAnyMedicines,
      "medication_used": provider.anyMedicinesController.text,
      "follow_meal_plan": provider.followYourMealPlan,
      "anything_missed_in_meal_plan":
          provider.missedAnythingMealPlanController.text,
      "follow_yoga_modules": provider.yogaModules,
      "missed_anything_in_yoga_plan":
          provider.missedAnythingYogaPlanController.text,
      "sleep": provider.sleep,
      "stool_formation": provider.stoolInfo,
      "dazziness_symptoms": provider.dizziness,
      "vomiting_symptoms": provider.vomiting,
      "loose_motion_symptoms": provider.looseMotion,
      "no_evacuation_symptoms": provider.noEvacuation,
      "extreme_headache_symptoms": provider.headache,
      "anxiety_symptoms": provider.anxiety,
      "previous_symptoms": provider.additionalConcernsController.text,
    };

    if (phase == "1") {
      common["any_symptoms"] = provider.symptomsStopping;
    } else if (phase == "4") {
      common["general_health"] = provider.generalHealth;
      common["compare_yesterday"] = provider.compareToYesterday;
      common["nourish_signs[]"] = provider.selectedNourishSigns.join(",");
    } else {
      common["general_health"] = provider.generalHealth;
      common["compare_yesterday"] = provider.compareToYesterday;
      common["part2_symptoms[]"] = provider.selectedSymptomsPart2.join(",");
      common["part3_symptoms[]"] = provider.selectedSymptomsPart3.join(",");
      common["healing_signs[]"] = provider.selectedNourishSigns.join(",");
    }

    return common;
  }

  SubmitMealPlanTrackerModel buildSubmitModel(
      String phase, MealPlanProvider provider) {
    final base = SubmitMealPlanTrackerModel(
      day: widget.proceedProgramDayModel!.day,
      phase: phase,
      anyMedications: provider.selectedAnyMedicines,
      medicationUsed: provider.anyMedicinesController.text,
      followMealPlan: provider.followYourMealPlan,
      anythingMissedInMealPlan: provider.missedAnythingMealPlanController.text,
      followYogaModules: provider.yogaModules,
      missedAnythingInYogaPlan: provider.missedAnythingYogaPlanController.text,
      sleep: provider.sleep,
      stoolFormation: provider.stoolInfo,
      dazzinessSymptoms: provider.dizziness,
      vomitingSymptoms: provider.vomiting,
      looseMotionSymptoms: provider.looseMotion,
      noEvacuationSymptoms: provider.noEvacuation,
      extremeHeadacheSymptoms: provider.headache,
      anxietySymptoms: provider.anxiety,
      previousSymptoms: provider.additionalConcernsController.text,
    );

    if (phase == "1") {
      base.anySymptoms = provider.symptomsStopping;
    } else if (phase == "4") {
      base.generalHealth = provider.generalHealth;
      base.compareToYesterday = provider.compareToYesterday;
      base.nourishSigns = provider.selectedNourishSigns.join(",");
    } else {
      base.generalHealth = provider.generalHealth;
      base.compareToYesterday = provider.compareToYesterday;
      base.part2Symptoms = provider.selectedSymptomsPart2.join(",");
      base.part3Symptoms = provider.selectedSymptomsPart3.join(",");
      base.healingSigns = provider.selectedNourishSigns.join(",");
      base.comment = widget.proceedProgramDayModel!.comment;
      base.patientMealTracking =
          widget.proceedProgramDayModel!.patientMealTracking;
    }

    return base;
  }

  bool showProgress = false;

  void proceed(SubmitMealPlanTrackerModel model, setstate) async {
    final provider = Provider.of<MealPlanProvider>(context, listen: false);

    if (croppedImage == null) {
      AppConfig().showSnackbar(context, "Please choose image", isError: true);
      return;
    }

    final result =
    await provider.submitMealPlanTrackerApi(model, croppedImage!);

    if (result is GetProceedModel) {
      final nextScreen = {
        "1": const DashboardScreen(index: 0),
        "2": const CombinedPrepMealTransScreen(stage: 1),
        "3": const CombinedPrepMealTransScreen(stage: 2),
        "4": const CombinedPrepMealTransScreen(stage: 3),
      }[widget.phases]!;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
            (route) => route.isFirst,
      );
    } else {
      final error = result as ErrorModel;
      AppConfig().showSnackbar(context, error.message ?? '', isError: true);
    }
  }

}
