import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/screens/combined_meal_plan/tracker_widgets/tracker_video_player.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../../model/chief_qa_model/get_chief_qa_list_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/error_model.dart';
import '../../../model/program_model/proceed_model/get_proceed_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/chief_question_repo/chief_question_repo.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../services/program_service/program_service.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/widgets.dart';
import '../../dashboard_screen.dart';
import '../../evalution_form/check_box_settings.dart';
import '../combined_meal_screen.dart';
import 'chief_question_page.dart';
import 'crop_image_widget.dart';
import 'option_selection_widget.dart';

class PhasesTracker extends StatefulWidget {
  final String? trackerVideoLink;

  /// this parameter is used to go back to dashboard
  /// if its true we r navigating back 2 times
  final bool isPreviousDaySheet;

  final SubmitMealPlanTrackerModel? proceedProgramDayModel;

  /// from is used for maintaining api url for meal and transition
  final String? phases;
  const PhasesTracker({
    Key? key,
    this.proceedProgramDayModel,
    this.trackerVideoLink,
    this.isPreviousDaySheet = false,
    this.phases,
  }) : super(key: key);

  @override
  State<PhasesTracker> createState() => _PhasesTrackerState();
}

class _PhasesTrackerState extends State<PhasesTracker> {
  int currentIndex = 0;
  final _pageController = PageController(initialPage: 0);

  bool showProgress = false;

  String followYourMealPlan = "";
  final missedAnythingMealPlanController = TextEditingController();
  final anyMedicinesController = TextEditingController();
  final additionalConcernsController = TextEditingController();
  String yogaModules = "";
  final missedAnythingYogaPlanController = TextEditingController();
  String sleep = "";
  String selectedAnyMedicines = "";
  String stoolInfo = "";
  String symptomsStopping = "";
  String generalHealth = "";
  String compareToYesterday = "";
  String dizziness = "";
  String vomiting = "";
  String looseMotion = "";
  String noEvacuation = "";
  String headache = "";
  String anxiety = "";
  String nourishSigns = "";

  List mealPlanList = [
    "Yes I followed",
    "No I missed",
    // "Yes I followed with the given timings",
    // "No I missed to follow"
  ];

  List yogaList = ["Yes", "No"];

  List sleepList = [
    "Sound sleep / uninterrupted sleep",
    "Disturbed sleep",
    "Difficulty to initiate the sleep",
    "Woke up with tiredness. Lethargy/headache",
    "Was awake the entire night,",
  ];

  List stoolInfoList = [
    "Separate hard lumps, like nuts(Difficult to pass)",
    "Sausage-shaped, but lumpy",
    "Like a sausage with cracks on the surface",
    "Like a smooth, soft sausage or snake",
    "Soft blobs with clear-cut edges (easy to pass)",
    "Fluffy pieces with ragged edges, a mushy stool",
    "Watery, entirely liquid",
    "No Evacuation",
  ];

  List generalHealthList = [
    "Very good",
    "Good",
    "Fair",
    "Poor",
  ];

  List compareToYesterdayList = [
    "Better",
    "The same",
    "Worse",
    "Much Worse",
  ];

  List symptomsBelowList = [
    "None",
    "Low",
    "Moderate",
    "Severe",
  ];

  List vomitingLooseMotionList = [
    "None",
    "1-2 times",
    "3-4 Times",
    "More than 5 times",
  ];

  List noEvacuationList = [
    "None",
    "Day 1",
    "Day 2",
    "Day 3",
  ];

  final nourishSignsCheckBox = <CheckBoxSettings>[
    CheckBoxSettings(
        title:
        "Satisfactory release of Solid waste matter / Gas from stomach and or Urine"),
    CheckBoxSettings(title: "Lightness in the Chest / Abdomen"),
    CheckBoxSettings(title: "Odour free burps"),
    CheckBoxSettings(title: "Freshness in the Mouth"),
    CheckBoxSettings(title: "Easily getting hungry, thirsty, or both"),
    CheckBoxSettings(
        title:
        "Clear tongue/Sense (absence of discharges from sense organs such as the skin's sweat or perspiration, the ears, the nose, the tongue, and the eyes)"),
    CheckBoxSettings(title: "Odour free breath"),
    CheckBoxSettings(title: "No Body odour"),
    CheckBoxSettings(title: "Weight loss"),
    CheckBoxSettings(title: "Peaceful Sleep"),
    CheckBoxSettings(title: "Easy Digestion"),
    CheckBoxSettings(title: "Increased energy levels"),
    CheckBoxSettings(title: "Reduced / absence of cravings"),
    CheckBoxSettings(title: "Feeling of internal wellbeing and happiness"),
    CheckBoxSettings(
        title:
        "Reduced / Absence of Detox related Recovery symptoms as mentioned in the previous question"),
    CheckBoxSettings(title: "None of the above"),
  ];
  List selectedNourishSigns = [];

  final symptomsPart2CheckBox = <CheckBoxSettings>[
    CheckBoxSettings(title: "Chronic burning sensation in the stomach"),
    CheckBoxSettings(
        title:
        "Sour Regurgitation/ Food Regurgitation.(Food Coming back to your mouth)"),
    CheckBoxSettings(title: "Fatigue"),
    CheckBoxSettings(title: "Frequent belching/burping"),
    CheckBoxSettings(title: "Frequent heartburn"),
    CheckBoxSettings(title: "Cramps in the abdomen"),
    CheckBoxSettings(title: "Something stuck in the throat"),
    CheckBoxSettings(title: "Consistent bloating and gas"),
    CheckBoxSettings(title: "Bitter, metallic taste in mouth in mornings"),
    CheckBoxSettings(
        title:
        "Blood in your stool (bright red blood on the tissue paper after a bowel movement)"),
    CheckBoxSettings(title: "Chronic anger, frustration and/or irritability"),
    CheckBoxSettings(title: "Wake regularly between 1 and 3 a.m."),
    CheckBoxSettings(title: "Frequent bad dreams/nightmares"),
    CheckBoxSettings(title: "Constipation"),
    CheckBoxSettings(title: "Painful bowel movements"),
    CheckBoxSettings(title: "None"),
  ];
  List selectedSymptomsPart2 = [];

  final symptomsPart3CheckBox = <CheckBoxSettings>[
    CheckBoxSettings(title: "Bad breath"),
    CheckBoxSettings(title: "Dry Mouth"),
    CheckBoxSettings(title: "Severe Thirst"),
    CheckBoxSettings(title: "Belching or burping after meals"),
    CheckBoxSettings(title: "Gas immediately following eating"),
    CheckBoxSettings(
        title:
        "Indigestion 1-3 hours after eating (upper abdomen pain, heaviness in the upper abdomen, burning sensation)"),
    CheckBoxSettings(title: "Increased Salivation"),
    CheckBoxSettings(title: "Lower bowel gas several hours after eating"),
    CheckBoxSettings(title: "Fatigue"),
    CheckBoxSettings(title: "Mucus in your stool"),
    CheckBoxSettings(title: "Lower abdominal pain and tenderness"),
    CheckBoxSettings(title: "Excess gas and flatulence"),
    CheckBoxSettings(
        title: "Abdominal pain relieved by bowel movement or passing gas"),
    CheckBoxSettings(
        title: "itching, burning pain and/or inflammation in the rectal area"),
    CheckBoxSettings(title: "None"),
  ];
  List selectedSymptomsPart3 = [];

  @override
  void initState() {
    super.initState();
    getQAList();
  }

  bool isLoading = false;
  List<String> chiefQAList = [];

  getQAList() async {
    setState(() {
      isLoading = true;
    });
    final result = await chefRepository.getChiefQuestionListRepo();
    print("result: $result");

    if (result.runtimeType == GetChiefQaListModel) {
      print("Ticket List");
      GetChiefQaListModel model = result as GetChiefQaListModel;

      chiefQAList = model.data ?? [];
    } else {
      ErrorModel model = result as ErrorModel;
      print("error: ${model.message}");
      setState(() {
        isLoading = false;
      });
    }
    setState(() {
      isLoading = false;
    });
    print(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 1.h),
              buildAppBar(
                    () {
                  Navigator.pop(context);
                },
              ),
              videoMp4Widget(
                  videoName: "Know more about Symptoms Tracker",
                  onTap: () {
                    debugPrint("Video Link : ${widget.trackerVideoLink}");
                    showDialog(
                      context: context, barrierDismissible: false,
                      barrierColor:
                      Colors.black.withOpacity(0.7), // Transparent overlay
                      builder: (BuildContext context) {
                        return Dialog(
                          backgroundColor: Colors
                              .transparent, // Make dialog background transparent
                          child: TrackerVideoPlayer(
                            url: widget.trackerVideoLink.toString(),
                          ),
                        );
                      },
                    );
                  }),
              Expanded(
                child: (isLoading)
                    ? Center(
                  child: buildCircularIndicator(),
                )
                    : PageView.builder(
                    padEnds: false,
                    itemCount: ("1" == widget.phases)
                        ? prepQuestions.length
                        : ("2" == widget.phases)
                        ? detoxQuestions.length
                        : ("3" == widget.phases)
                        ? healingQuestions.length
                        : nourishQuestions.length,
                    physics: const NeverScrollableScrollPhysics(),
                    controller: _pageController,
                    onPageChanged: (page) {
                      setState(() {
                        currentIndex = page;
                        print("Current Page: $currentIndex");
                      });
                    },
                    itemBuilder: (context, index) {
                      return ("1" == widget.phases)
                          ? prepQuestions[index]
                          : ("2" == widget.phases)
                          ? detoxQuestions[index]
                          : ("3" == widget.phases)
                          ? healingQuestions[index]
                          : nourishQuestions[index];
                    }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  videoMp4Widget({required VoidCallback onTap, String? videoName}) {
    return InkWell(
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        child: Row(
          children: [
            SizedBox(width: 2.w),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                "assets/images/meal_placeholder.png",
                height: 40,
                width: 45,
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
                child: Text(
                  videoName ?? "Symptom Tracker.mp4",
                  style: const TextStyle(fontFamily: kFontBook),
                )),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                "assets/images/arrow_for_video.png",
                height: 35,
              ),
            ),
            SizedBox(width: 1.w),
          ],
        ),
      ),
    );
  }

  late List<Widget> prepQuestions = [
    if (chiefQAList.isNotEmpty)
      ChiefQuestionPage(
        phases: widget.phases,
        proceedProgramDayModel: widget.proceedProgramDayModel,
        controller: _pageController,
      ),
    buildMainPage(
      child: qusPage1(),
      btnTitle: "Next",
      func: () {
        if (followYourMealPlan.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Follow your Meal Plan",
              isError: true);
        } else if (yogaModules.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select your Yoga modules",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage2(),
      btnTitle: "Next",
      func: () {
        if (sleep.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Sleep", isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage3(),
      btnTitle: "Next",
      func: () {
        if (stoolInfo.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Stool formation",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: prepQusPage(),
      btnTitle: "Next",
      func: () {
        if (symptomsStopping.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Symptom Stopping",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage5(),
      btnTitle: "Next",
      func: () {
        if (dizziness.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Dizziness", isError: true);
        } else if (vomiting.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Vomiting", isError: true);
        } else if (looseMotion.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Loose Motion",
              isError: true);
        } else if (noEvacuation.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select No Evacuation",
              isError: true);
        } else if (headache.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Extreme Headache",
              isError: true);
        } else if (anxiety.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Anxiety/Panic attacks",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage9(),
      btnTitle: "Next",
      func: () {
        if (additionalConcernsController.text.isEmpty) {
          AppConfig().showSnackbar(context, "Please Enter Additional Concerns",
              isError: true);
        } else if (selectedAnyMedicines.isEmpty) {
          AppConfig().showSnackbar(context,
              "Please medical exam or taken any medications during the program",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    qusPage10(),
  ];

  late List<Widget> detoxQuestions =
  [
    buildMainPage(
      child: qusPage1(),
      btnTitle: "Next",
      func: () {
        if (followYourMealPlan.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Follow your Meal Plan",
              isError: true);
        } else if (yogaModules.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select your Yoga modules",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage2(),
      btnTitle: "Next",
      func: () {
        if (sleep.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Sleep", isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage3(),
      btnTitle: "Next",
      func: () {
        if (stoolInfo.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Stool formation",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage4(),
      btnTitle: "Next",
      func: () {
        if (generalHealth.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select General Health",
              isError: true);
        } else if (compareToYesterday.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Compare to Yesterday",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage5(),
      btnTitle: "Next",
      func: () {
        if (dizziness.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Dizziness", isError: true);
        } else if (vomiting.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Vomiting", isError: true);
        } else if (looseMotion.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Loose Motion",
              isError: true);
        } else if (noEvacuation.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select No Evacuation",
              isError: true);
        } else if (headache.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Extreme Headache",
              isError: true);
        } else if (anxiety.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Anxiety/Panic attacks",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage6(),
      btnTitle: "Next",
      func: () {
        if (selectedSymptomsPart2.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Symptoms Part 2",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage7(),
      btnTitle: "Next",
      func: () {
        if (selectedSymptomsPart3.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Symptoms Part 3",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage8(),
      btnTitle: "Next",
      func: () {
        if (selectedNourishSigns.isEmpty) {
          AppConfig().showSnackbar(
              context,
              widget.phases == "2"
                  ? "Please Select Detox Signs"
                  : "Please Select Healing Signs",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage9(),
      btnTitle: "Next",
      func: () {
        if (additionalConcernsController.text.isEmpty) {
          AppConfig().showSnackbar(context, "Please Enter Additional Concerns",
              isError: true);
        } else if (selectedAnyMedicines.isEmpty) {
          AppConfig().showSnackbar(context,
              "Please medical exam or taken any medications during the program",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    qusPage10(),
  ];

  late List<Widget> healingQuestions = [
    if (chiefQAList.isNotEmpty)
      ChiefQuestionPage(
        phases: widget.phases,
        proceedProgramDayModel: widget.proceedProgramDayModel,
        controller: _pageController,
      ),
    buildMainPage(
      child: qusPage1(),
      btnTitle: "Next",
      func: () {
        if (followYourMealPlan.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Follow your Meal Plan",
              isError: true);
        } else if (yogaModules.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select your Yoga modules",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage2(),
      btnTitle: "Next",
      func: () {
        if (sleep.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Sleep", isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage3(),
      btnTitle: "Next",
      func: () {
        if (stoolInfo.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Stool formation",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage4(),
      btnTitle: "Next",
      func: () {
        if (generalHealth.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select General Health",
              isError: true);
        } else if (compareToYesterday.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Compare to Yesterday",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage5(),
      btnTitle: "Next",
      func: () {
        if (dizziness.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Dizziness", isError: true);
        } else if (vomiting.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Vomiting", isError: true);
        } else if (looseMotion.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Loose Motion",
              isError: true);
        } else if (noEvacuation.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select No Evacuation",
              isError: true);
        } else if (headache.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Extreme Headache",
              isError: true);
        } else if (anxiety.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Anxiety/Panic attacks",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage6(),
      btnTitle: "Next",
      func: () {
        if (selectedSymptomsPart2.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Symptoms Part 2",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage7(),
      btnTitle: "Next",
      func: () {
        if (selectedSymptomsPart3.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Symptoms Part 3",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage8(),
      btnTitle: "Next",
      func: () {
        if (selectedNourishSigns.isEmpty) {
          AppConfig().showSnackbar(
              context,
              widget.phases == "2"
                  ? "Please Select Detox Signs"
                  : "Please Select Healing Signs",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage9(),
      btnTitle: "Next",
      func: () {
        if (additionalConcernsController.text.isEmpty) {
          AppConfig().showSnackbar(context, "Please Enter Additional Concerns",
              isError: true);
        } else if (selectedAnyMedicines.isEmpty) {
          AppConfig().showSnackbar(context,
              "Please medical exam or taken any medications during the program",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    qusPage10(),
  ];

  late List<Widget> nourishQuestions = [
    if (chiefQAList.isNotEmpty)
      ChiefQuestionPage(
        phases: widget.phases,
        proceedProgramDayModel: widget.proceedProgramDayModel,
        controller: _pageController,
      ),
    buildMainPage(
      child: qusPage1(),
      btnTitle: "Next",
      func: () {
        if (followYourMealPlan.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Follow your Meal Plan",
              isError: true);
        } else if (yogaModules.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select your Yoga modules",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage2(),
      btnTitle: "Next",
      func: () {
        if (sleep.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Sleep", isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage3(),
      btnTitle: "Next",
      func: () {
        if (stoolInfo.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Stool formation",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage4(),
      btnTitle: "Next",
      func: () {
        if (generalHealth.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select General Health",
              isError: true);
        } else if (compareToYesterday.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Compare to Yesterday",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage5(),
      btnTitle: "Next",
      func: () {
        if (dizziness.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Dizziness", isError: true);
        } else if (vomiting.isEmpty) {
          AppConfig()
              .showSnackbar(context, "Please Select Vomiting", isError: true);
        } else if (looseMotion.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Loose Motion",
              isError: true);
        } else if (noEvacuation.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select No Evacuation",
              isError: true);
        } else if (headache.isEmpty) {
          AppConfig().showSnackbar(context, "Please Select Extreme Headache",
              isError: true);
        } else if (anxiety.isEmpty) {
          AppConfig().showSnackbar(
              context, "Please Select Anxiety/Panic attacks",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage8(),
      btnTitle: "Next",
      func: () {
        if (selectedNourishSigns.isEmpty) {
          AppConfig().showSnackbar(
              context,
              widget.phases == "2"
                  ? "Please Select Detox Signs"
                  : widget.phases == "3"
                  ? "Please Select Healing Signs"
                  : "Please Select Nourish Signs",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    buildMainPage(
      child: qusPage9(),
      btnTitle: "Next",
      func: () {
        if (additionalConcernsController.text.isEmpty) {
          AppConfig().showSnackbar(context, "Please Enter Additional Concerns",
              isError: true);
        } else if (selectedAnyMedicines.isEmpty) {
          AppConfig().showSnackbar(context,
              "Please medical exam or taken any medications during the program",
              isError: true);
        } else {
          _pageController
              .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear)
              .then((value) {});
        }
      },
    ),
    qusPage10(),
  ];

  buildMainPage({Widget? child, String? btnTitle, VoidCallback? func}) {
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
        Positioned(
          right: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: EdgeInsets.only(bottom: 2.h, right: 3.w),
              child: ButtonWidget(
                onPressed: func ?? () {},
                text: btnTitle ?? '',
                isLoading: false,
                // buttonWidth: MediaQuery.of(context).size.shortestSide <
                //     600
                //     ? 20.w
                //     : 8.w,
              ),
            ),
          ),
        ),
      ],
    );
  }

  qusPage1() {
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
              children: mealPlanList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      followYourMealPlan = e as String;
                      print("Radio Button : $followYourMealPlan");
                    });
                  },
                  title: e,
                  isSelected: followYourMealPlan == e,
                  buttonWidth: MediaQuery.of(context).size.shortestSide <
                      600
                      ? 22.w
                      : 12.w,
                  buttonColor: e == "No I missed"
                      ? followYourMealPlan == "No I missed"
                      ? gsecondaryColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.2)
                      : followYourMealPlan == "Yes I followed"
                      ? newDashboardGreenButtonColor.withOpacity(0.7)
                      : newDashboardGreenButtonColor.withOpacity(0.4),
                  borderColor: e == "No I missed"
                      ? followYourMealPlan == "No I missed"
                      ? gsecondaryColor
                      : gsecondaryColor.withOpacity(0)
                      : followYourMealPlan == "Yes I followed"
                      ? newDashboardGreenButtonColor
                      : newDashboardGreenButtonColor.withOpacity(0),
                  textColor: e == "No I missed"
                      ? followYourMealPlan == "No I missed"
                      ? gWhiteColor
                      : gsecondaryColor
                      : followYourMealPlan == "Yes I followed"
                      ? gWhiteColor
                      : gPrimaryColor,
                ),
              )
                  .toList(),
            ),
          ),
          followYourMealPlan == "No I missed"
              ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 3.w,
            ),
            child: Column(
              children: [
                buildLabelTextField(
                    "If you missed anything in the Meal plan, Please let us know what it is?",
                    fontSize: questionFont),
                buildTextFormField(missedAnythingMealPlanController,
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
                children: yogaList
                    .map(
                      (e) => OptionSelectionWidget(
                    func: () {
                      setstate(() {
                        yogaModules = e as String;

                        print("Radio Button : $yogaModules");
                      });
                    },
                    title: e,
                    isSelected: yogaModules == e,
                    buttonWidth: MediaQuery.of(context).size.shortestSide <
                        600
                        ? 22.w
                        : 12.w,
                    buttonColor: e == "No"
                        ? yogaModules == "No"
                        ? gsecondaryColor.withOpacity(0.6)
                        : gsecondaryColor.withOpacity(0.2)
                        : yogaModules == "Yes"
                        ? newDashboardGreenButtonColor.withOpacity(0.7)
                        : newDashboardGreenButtonColor.withOpacity(0.4),
                    borderColor: e == "No"
                        ? yogaModules == "No"
                        ? gsecondaryColor
                        : gsecondaryColor.withOpacity(0)
                        : yogaModules == "Yes"
                        ? newDashboardGreenButtonColor
                        : newDashboardGreenButtonColor.withOpacity(0),
                    textColor: e == "No"
                        ? yogaModules == "No"
                        ? gWhiteColor
                        : gsecondaryColor
                        : yogaModules == "Yes"
                        ? gWhiteColor
                        : gPrimaryColor,
                  ),
                )
                    .toList()),
          ),
          yogaModules == "No"
              ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 6.w,
            ),
            child: Column(
              children: [
                buildLabelTextField(
                    "If you missed anything in the yoga plan, Please let us know what it is?",
                    fontSize: questionFont),
                buildTextFormField(missedAnythingYogaPlanController,
                    "'Please Enter Yoga Plan';")
              ],
            ),
          )
              : const SizedBox(),
        ],
      );
    });
  }

  qusPage2() {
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
              children: sleepList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      sleep = e;

                      print("Radio Button : $sleep");
                    });
                  },
                  title: e,
                  isSelected: sleep == e,
                  buttonWidth: 70.w,
                  buttonColor: sleep == e
                      ? (e == "Sound sleep / uninterrupted sleep"
                      ? newDashboardGreenButtonColor
                      .withOpacity(0.6) // Green for the first item
                      : gsecondaryColor.withOpacity(
                      0.6)) // Red for other selected items
                      : gWhiteColor, // Default white color
                  borderColor: sleep == e
                      ? Colors.transparent // Red for other selected items
                      : newDashboardGreenButtonColor,
                  textColor: sleep == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }

  qusPage3() {
    return StatefulBuilder(builder: (_, setstate) {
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
              children: stoolInfoList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      stoolInfo = e;
                      print("Radio Button : $stoolInfo");
                    });
                  },
                  title: e,
                  isSelected: stoolInfo == e,
                  buttonWidth: 70.w,
                  buttonColor: stoolInfo == e
                      ? ((e == "Watery, entirely liquid" ||
                      e == "No Evacuation")
                      ? gsecondaryColor
                      .withOpacity(0.6) // Green for the first item
                      : newDashboardGreenButtonColor.withOpacity(
                      0.6)) // Red for other selected items
                      : gWhiteColor,
                  // stoolInfo == e
                  //     ? newDashboardGreenButtonColor.withOpacity(0.6)
                  //     : gWhiteColor,
                  borderColor: stoolInfo == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: stoolInfo == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }

  qusPage4() {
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
              children: generalHealthList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      generalHealth = e;

                      print("Radio Button : $generalHealth");
                    });
                  },
                  title: e,
                  isSelected: generalHealth == e,
                  buttonWidth: 20.w,
                  buttonColor: generalHealth == e
                      ? ((e == "Fair" || e == "Poor")
                      ? gsecondaryColor
                      .withOpacity(0.6) // Green for the first item
                      : newDashboardGreenButtonColor.withOpacity(
                      0.6)) // Red for other selected items
                      : gWhiteColor,
                  borderColor: generalHealth == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: generalHealth == e ? gWhiteColor : gBlackColor,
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
              children: compareToYesterdayList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      compareToYesterday = e;
                      print("Radio Button : $compareToYesterday");
                    });
                  },
                  title: e,
                  isSelected: compareToYesterday == e,
                  buttonWidth: 20.w,
                  buttonColor: compareToYesterday == e
                      ? ((e == "Worse" || e == "Much Worse")
                      ? gsecondaryColor
                      .withOpacity(0.6) // Green for the first item
                      : newDashboardGreenButtonColor.withOpacity(
                      0.6)) // Red for other selected items
                      : gWhiteColor,
                  borderColor: compareToYesterday == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor:
                  compareToYesterday == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
        ],
      );
    });
  }

  qusPage5() {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "PART 1: SYMPTOMS",
            fontSize: headingFont,
          ),
          SizedBox(height: 1.5.h),
          buildLabelTextField("Dizziness", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: symptomsBelowList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      dizziness = e;

                      print("Radio Button : $dizziness");
                    });
                  },
                  title: e,
                  isSelected: dizziness == e,
                  buttonWidth: 20.w,
                  buttonColor: dizziness == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: dizziness == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: dizziness == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          SizedBox(height: 2.h),
          buildLabelTextField("Vomiting", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: vomitingLooseMotionList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      vomiting = e;

                      print("Radio Button : $vomiting");
                    });
                  },
                  title: e,
                  isSelected: vomiting == e,
                  buttonWidth: 20.w,
                  buttonColor: vomiting == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: vomiting == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: vomiting == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          buildLabelTextField("Loose Motion", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: vomitingLooseMotionList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      looseMotion = e;

                      print("Radio Button : $looseMotion");
                    });
                  },
                  title: e,
                  isSelected: looseMotion == e,
                  buttonWidth: 20.w,
                  buttonColor: looseMotion == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: looseMotion == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: looseMotion == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          SizedBox(height: 2.h),
          buildLabelTextField("No Evacuation", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: noEvacuationList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      noEvacuation = e;

                      print("Radio Button : $noEvacuation");
                    });
                  },
                  title: e,
                  isSelected: noEvacuation == e,
                  buttonWidth: 20.w,
                  buttonColor: noEvacuation == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: noEvacuation == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: noEvacuation == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          buildLabelTextField("Headache", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: symptomsBelowList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      headache = e;

                      print("Radio Button : $headache");
                    });
                  },
                  title: e,
                  isSelected: headache == e,
                  buttonWidth: 20.w,
                  buttonColor: headache == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: headache == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: headache == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          SizedBox(height: 2.h),
          buildLabelTextField("Anxiety/Panic Attacks", fontSize: questionFont),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              alignment: WrapAlignment.center,
              children: symptomsBelowList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      anxiety = e;

                      print("Radio Button : $anxiety");
                    });
                  },
                  title: e,
                  isSelected: anxiety == e,
                  buttonWidth: 20.w,
                  buttonColor: anxiety == e
                      ? (e == "None"
                      ? newDashboardGreenButtonColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.6))
                      : gWhiteColor,
                  borderColor: anxiety == e
                      ? Colors.transparent
                      : newDashboardGreenButtonColor,
                  textColor: anxiety == e ? gWhiteColor : gBlackColor,
                ),
              )
                  .toList(),
            ),
          ),
          SizedBox(height: 3.h),
        ],
      );
    });
  }

  qusPage6() {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "PART 2: SYMPTOMS",
            fontSize: questionFont,
          ),
          ...symptomsPart2CheckBox
              .map((e) => buildHealthCheckBox(e, "2", setstate))
              .toList(),
        ],
      );
    });
  }

  qusPage7() {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "PART 3: SYMPTOMS",
            fontSize: questionFont,
          ),
          ...symptomsPart3CheckBox
              .map((e) => buildHealthCheckBox(e, "3", setstate))
              .toList(),
        ],
      );
    });
  }

  qusPage8() {
    return StatefulBuilder(builder: (_, setstate) {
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
          ...nourishSignsCheckBox
              .map((e) => buildHealthCheckBox(e, "1", setstate))
              .toList(),
        ],
      );
    });
  }

  qusPage9() {
    return StatefulBuilder(builder: (_, setstate) {
      return Column(
        children: [
          buildLabelTextFields(
            "Please do let us know if there are any additional concerns you may have besides the symptoms previously mentioned.",
            fontSize: questionFont,
          ),
          SizedBox(
            width: double.maxFinite,
            child: buildTextFormField(additionalConcernsController,
                "Please Enter any additional concerns"),
          ),
          buildLabelTextFields(
            "Have you had a medical exam or taken any medications during the program?",
            fontSize: questionFont,
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 3.h),
            child: Wrap(
              children: yogaList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      selectedAnyMedicines = e as String;
                      print("Radio Button : $selectedAnyMedicines");
                    });
                  },
                  title: e,
                  isSelected: selectedAnyMedicines == e,
                  buttonWidth: 20.w,
                  buttonColor: e == "No"
                      ? selectedAnyMedicines == "No"
                      ? gsecondaryColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.2)
                      : selectedAnyMedicines == "Yes"
                      ? newDashboardGreenButtonColor.withOpacity(0.7)
                      : newDashboardGreenButtonColor.withOpacity(0.4),
                  borderColor: e == "No"
                      ? selectedAnyMedicines == "No"
                      ? gsecondaryColor
                      : gsecondaryColor.withOpacity(0)
                      : selectedAnyMedicines == "Yes"
                      ? newDashboardGreenButtonColor
                      : newDashboardGreenButtonColor.withOpacity(0),
                  textColor: e == "No"
                      ? selectedAnyMedicines == "No"
                      ? gWhiteColor
                      : gsecondaryColor
                      : selectedAnyMedicines == "Yes"
                      ? gWhiteColor
                      : gPrimaryColor,
                ),
              )
                  .toList(),
            ),
          ),
          SizedBox(height: 3.h),
          selectedAnyMedicines == "Yes"
              ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 6.w,
            ),
            child: Column(
              children: [
                buildLabelTextField(
                    "If you had a medical exam or taken any medications during the program, Please let us know what it is?",
                    fontSize: questionFont),
                buildTextFormField(anyMedicinesController,
                    "'Please Enter any medications';")
              ],
            ),
          )
              : const SizedBox(),
        ],
      );
    });
  }

  qusPage10() {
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
                  onPressed: showProgress
                      ? () {}
                      : () {
                    if (imagePath == null) {
                      AppConfig().showSnackbar(
                          context, "Please Choose File",
                          isError: true);
                    } else {
                      if (widget.phases == "1") {
                        Map<String, String> m = {
                          // "phase": "1",
                          // "day": widget.day,
                          "any_medications": selectedAnyMedicines,
                          "medication_used": anyMedicinesController
                              .text
                              .toString(),
                          "follow_meal_plan": followYourMealPlan,
                          "anything_missed_in_meal_plan":
                          missedAnythingMealPlanController.text
                              .toString(),
                          "follow_yoga_modules": yogaModules,
                          "missed_anything_in_yoga_plan":
                          missedAnythingYogaPlanController.text
                              .toString(),
                          "sleep": sleep,
                          "stool_formation": stoolInfo,
                          "any_symptoms": symptomsStopping,
                          "dazziness_symptoms": dizziness,
                          "vomiting_symptoms": vomiting,
                          "loose_motion_symptoms": looseMotion,
                          "no_evacuation_symptoms": noEvacuation,
                          "extreme_headache_symptoms": headache,
                          "anxiety_symptoms": anxiety,
                          "previous_symptoms":
                          additionalConcernsController.text
                              .toString(),
                        };
                        print("Map : $m");
                        proceed(m, setstate);
                      } else if (widget.phases == "4") {
                        Map<String, String> m = {
                          // "phone": widget.phone,
                          // "phase": "4",
                          // "day": widget.day,
                          "any_medications": selectedAnyMedicines,
                          "medication_used": anyMedicinesController
                              .text
                              .toString(),
                          "follow_meal_plan": followYourMealPlan,
                          "anything_missed_in_meal_plan":
                          missedAnythingMealPlanController.text
                              .toString(),
                          "follow_yoga_modules": yogaModules,
                          "missed_anything_in_yoga_plan":
                          missedAnythingYogaPlanController.text
                              .toString(),
                          "sleep": sleep,
                          "stool_formation": stoolInfo,
                          "general_health": generalHealth,
                          "compare_yesterday": compareToYesterday,
                          "dazziness_symptoms": dizziness,
                          "vomiting_symptoms": vomiting,
                          "loose_motion_symptoms": looseMotion,
                          "no_evacuation_symptoms": noEvacuation,
                          "extreme_headache_symptoms": headache,
                          "anxiety_symptoms": anxiety,
                          "nourish_signs[]":
                          selectedNourishSigns.join(","),
                          "previous_symptoms":
                          additionalConcernsController.text
                              .toString(),
                        };
                        print("Map : $m");
                        proceed(m, setstate);
                      } else {
                        Map<String, String> m = {
                          // "phone": widget.phone,
                          // "phase": widget.phases == "2" ? "2" : "3",
                          // "day": widget.day,
                          "any_medications": selectedAnyMedicines,
                          "medication_used": anyMedicinesController
                              .text
                              .toString(),
                          "follow_meal_plan": followYourMealPlan,
                          "anything_missed_in_meal_plan":
                          missedAnythingMealPlanController.text
                              .toString(),
                          "follow_yoga_modules": yogaModules,
                          "missed_anything_in_yoga_plan":
                          missedAnythingYogaPlanController.text
                              .toString(),
                          "sleep": sleep,
                          "stool_formation": stoolInfo,
                          "general_health": generalHealth,
                          "compare_yesterday": compareToYesterday,
                          "dazziness_symptoms": dizziness,
                          "vomiting_symptoms": vomiting,
                          "loose_motion_symptoms": looseMotion,
                          "no_evacuation_symptoms": noEvacuation,
                          "extreme_headache_symptoms": headache,
                          "anxiety_symptoms": anxiety,
                          "part2_symptoms[]":
                          selectedSymptomsPart2.join(","),
                          "part3_symptoms[]":
                          selectedSymptomsPart3.join(","),
                          "healing_signs[]":
                          selectedNourishSigns.join(","),
                          "previous_symptoms":
                          additionalConcernsController.text
                              .toString(),
                        };
                        print("Map : $m");
                        proceed(m, setstate);
                      }
                    }
                  },
                  isLoading: showProgress,
                  // buttonWidth: MediaQuery.of(context).size.shortestSide <
                  //     600
                  //     ? 20.w
                  //     : 8.w,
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

  prepQusPage() {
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
              children: yogaList
                  .map(
                    (e) => OptionSelectionWidget(
                  func: () {
                    setstate(() {
                      symptomsStopping = e;

                      print("Radio Button : $symptomsStopping");
                    });
                  },
                  title: e,
                  isSelected: symptomsStopping == e,
                  buttonWidth: 20.w,
                  buttonColor: e == "No"
                      ? symptomsStopping == "No"
                      ? gsecondaryColor.withOpacity(0.6)
                      : gsecondaryColor.withOpacity(0.2)
                      : symptomsStopping == "Yes"
                      ? newDashboardGreenButtonColor.withOpacity(0.7)
                      : newDashboardGreenButtonColor.withOpacity(0.4),
                  borderColor: e == "No"
                      ? symptomsStopping == "No"
                      ? gsecondaryColor
                      : gsecondaryColor.withOpacity(0)
                      : symptomsStopping == "Yes"
                      ? newDashboardGreenButtonColor
                      : newDashboardGreenButtonColor.withOpacity(0),
                  textColor: e == "No"
                      ? symptomsStopping == "No"
                      ? gWhiteColor
                      : gsecondaryColor
                      : symptomsStopping == "Yes"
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

  buildTextFormField(TextEditingController controller, String validText,
      {bool isNum = false}) {
    return Container(
      height: 10.h,
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      margin: EdgeInsets.only(left: 4.w, right: 4.w, top: 2.h, bottom: 5.h),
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

  buildHealthCheckBox(
      CheckBoxSettings healthCheckBox, String from, Function setstate) {
    return CheckboxListTile(
      visualDensity: const VisualDensity(vertical: -3),
      // to compact
      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
      controlAffinity: ListTileControlAffinity.leading,
      title: Transform.translate(
        offset: const Offset(-10, 0),
        child: Text(
          healthCheckBox.title.toString(),
          style: buildTextStyle(
              color:
              healthCheckBox.value == true ? gBlackColor : gHintTextColor,
              fontFamily:
              healthCheckBox.value == true ? kFontMedium : kFontBook),
        ),
      ),
      dense: true,
      activeColor: gsecondaryColor,
      value: healthCheckBox.value,
      onChanged: (v) {
        print(v);
        if (from == '1') {
          if (healthCheckBox.title == nourishSignsCheckBox.last.title) {
            print("if");
            setstate(() {
              selectedNourishSigns.clear();
              for (var element in nourishSignsCheckBox) {
                element.value = false;
              }
              if (v == true) {
                selectedNourishSigns.add(healthCheckBox.title!);
              }
              healthCheckBox.value = v;
            });
          } else {
            print("else");
            if (selectedNourishSigns
                .contains(nourishSignsCheckBox.last.title)) {
              print("if");
              setstate(() {
                selectedNourishSigns.clear();
                nourishSignsCheckBox.last.value = false;
              });
            }
            if (v == true) {
              setstate(() {
                selectedNourishSigns.add(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            } else {
              setstate(() {
                selectedNourishSigns.remove(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            }
          }
          print(selectedNourishSigns);
        } else if (from == '2') {
          if (healthCheckBox.title == symptomsPart2CheckBox.last.title) {
            print("if");
            setstate(() {
              selectedSymptomsPart2.clear();
              for (var element in symptomsPart2CheckBox) {
                element.value = false;
                // if(element.title != symptomsCheckBox2.last.title){
                // }
              }
              if (v == true) {
                selectedSymptomsPart2.add(healthCheckBox.title);
                healthCheckBox.value = v;
              } else {
                selectedSymptomsPart2.remove(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
          } else {
            // print("else");
            if (v == true) {
              // print("if");
              setstate(() {
                if (selectedSymptomsPart2
                    .contains(symptomsPart2CheckBox.last.title)) {
                  // print("if");
                  selectedSymptomsPart2.removeWhere(
                          (element) => element == symptomsPart2CheckBox.last.title);
                  for (var element in symptomsPart2CheckBox) {
                    element.value = false;
                  }
                }
                selectedSymptomsPart2.add(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            } else {
              setstate(() {
                selectedSymptomsPart2.remove(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            }
          }
          print(selectedSymptomsPart2);
        } else if (from == '3') {
          if (healthCheckBox.title == symptomsPart3CheckBox.last.title) {
            print("if");
            setstate(() {
              selectedSymptomsPart3.clear();
              for (var element in symptomsPart3CheckBox) {
                element.value = false;
                // if(element.title != symptomsCheckBox2.last.title){
                // }
              }
              if (v == true) {
                selectedSymptomsPart3.add(healthCheckBox.title);
                healthCheckBox.value = v;
              } else {
                selectedSymptomsPart3.remove(healthCheckBox.title!);
                healthCheckBox.value = v;
              }
            });
          } else {
            // print("else");
            if (v == true) {
              // print("if");
              setstate(() {
                if (selectedSymptomsPart3
                    .contains(symptomsPart3CheckBox.last.title)) {
                  // print("if");
                  selectedSymptomsPart3.removeWhere(
                          (element) => element == symptomsPart3CheckBox.last.title);
                  for (var element in symptomsPart3CheckBox) {
                    element.value = false;
                  }
                }
                selectedSymptomsPart3.add(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            } else {
              setstate(() {
                selectedSymptomsPart3.remove(healthCheckBox.title!);
                healthCheckBox.value = v;
              });
            }
          }
          print(selectedSymptomsPart3);
        }
      },
    );
  }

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

  // Future<Uint8List?> compressImageToBelow1MB(Uint8List imageBytes) async {
  //   final imageElement = html.ImageElement();
  //
  //   // Load image from Uint8List
  //   final completer = Completer<void>();
  //   imageElement.onLoad.listen((e) => completer.complete());
  //   imageElement.src = html.Blob([imageBytes]).toString();
  //
  //   await completer.future; // Wait for the image to load
  //
  //   int width = imageElement.width ?? 0;
  //   int height = imageElement.height ?? 0;
  //
  //   // Create canvas to draw the image
  //   final canvas = html.CanvasElement(width: width, height: height);
  //   final ctx = canvas.context2D;
  //
  //   // Resize and compress image iteratively until it's below 1MB
  //   double quality = 0.7;
  //   double scaleFactor = 0.8;
  //   Uint8List? compressedUint8List;
  //
  //   while (
  //   compressedUint8List == null || compressedUint8List.length > 1000000) {
  //     // Resize the image based on scaleFactor
  //     final resizedWidth = (width * scaleFactor).toInt();
  //     final resizedHeight = (height * scaleFactor).toInt();
  //
  //     // Clear the canvas and redraw with the new dimensions
  //     canvas.width = resizedWidth;
  //     canvas.height = resizedHeight;
  //     ctx.clearRect(
  //         0, 0, resizedWidth, resizedHeight); // Clear canvas before redrawing
  //     ctx.drawImageScaled(imageElement, 0, 0, resizedWidth, resizedHeight);
  //
  //     // Compress image using the canvas and reduce quality incrementally
  //     final compressedDataUrl = canvas.toDataUrl('image/jpeg', quality);
  //
  //     // Convert compressed Data URL to Uint8List
  //     final compressedBytes = await html.HttpRequest.request(
  //       compressedDataUrl,
  //       responseType: 'arraybuffer',
  //     );
  //
  //     compressedUint8List = compressedBytes.response as Uint8List;
  //
  //     // Reduce scaleFactor and quality for next iteration if needed
  //     scaleFactor *= 0.9; // Reduce size further by scaling down
  //     quality -= 0.1; // Lower the quality to compress more
  //     if (quality < 0.3) {
  //       break; // Stop reducing quality if it's too low
  //     }
  //   }
  //
  //   print('Final compressed image size: ${compressedUint8List.length}');
  //   return compressedUint8List;
  // }

  void proceed(Map m, setstate) async {
    setstate(() {
      showProgress = true;
    });

    SubmitMealPlanTrackerModel? model;
    print("day => ${widget.proceedProgramDayModel!.day}");

    model = ("1" == widget.phases)
        ? SubmitMealPlanTrackerModel(
      day: widget.proceedProgramDayModel!.day,
      // userProgramStatusTracking: '1',
      phase: widget.phases,
      anyMedications: selectedAnyMedicines,
      medicationUsed: anyMedicinesController.text.toString(),
      followMealPlan: followYourMealPlan,
      anythingMissedInMealPlan:
      missedAnythingMealPlanController.text.toString(),
      followYogaModules: yogaModules,
      missedAnythingInYogaPlan:
      missedAnythingYogaPlanController.text.toString(),
      sleep: sleep,
      stoolFormation: stoolInfo,
      anySymptoms: symptomsStopping,
      dazzinessSymptoms: dizziness,
      vomitingSymptoms: vomiting,
      looseMotionSymptoms: looseMotion,
      noEvacuationSymptoms: noEvacuation,
      extremeHeadacheSymptoms: headache,
      anxietySymptoms: anxiety,
      previousSymptoms: additionalConcernsController.text.toString(),
    )
        : ("2" == widget.phases || "3" == widget.phases)
        ? SubmitMealPlanTrackerModel(
      patientMealTracking:
      widget.proceedProgramDayModel!.patientMealTracking,
      comment: widget.proceedProgramDayModel!.comment,
      // userProgramStatusTracking: '1',
      day: widget.proceedProgramDayModel!.day,
      phase: widget.phases == "2" ? "2" : "3",
      anyMedications: selectedAnyMedicines,
      medicationUsed: anyMedicinesController.text.toString(),
      followMealPlan: followYourMealPlan,
      anythingMissedInMealPlan:
      missedAnythingMealPlanController.text.toString(),
      followYogaModules: yogaModules,
      missedAnythingInYogaPlan:
      missedAnythingYogaPlanController.text.toString(),
      sleep: sleep,
      stoolFormation: stoolInfo,
      generalHealth: generalHealth,
      compareToYesterday: compareToYesterday,
      dazzinessSymptoms: dizziness,
      vomitingSymptoms: vomiting,
      looseMotionSymptoms: looseMotion,
      noEvacuationSymptoms: noEvacuation,
      extremeHeadacheSymptoms: headache,
      anxietySymptoms: anxiety,
      part2Symptoms: selectedSymptomsPart2.join(","),
      part3Symptoms: selectedSymptomsPart3.join(","),
      healingSigns: selectedNourishSigns.join(","),
      previousSymptoms: additionalConcernsController.text.toString(),
    )
        : SubmitMealPlanTrackerModel(
      day: widget.proceedProgramDayModel!.day,
      // userProgramStatusTracking: '1',
      phase: "4",
      anyMedications: selectedAnyMedicines,
      medicationUsed: anyMedicinesController.text.toString(),
      followMealPlan: followYourMealPlan,
      anythingMissedInMealPlan:
      missedAnythingMealPlanController.text.toString(),
      followYogaModules: yogaModules,
      missedAnythingInYogaPlan:
      missedAnythingYogaPlanController.text.toString(),
      sleep: sleep,
      stoolFormation: stoolInfo,
      generalHealth: generalHealth,
      compareToYesterday: compareToYesterday,
      dazzinessSymptoms: dizziness,
      vomitingSymptoms: vomiting,
      looseMotionSymptoms: looseMotion,
      noEvacuationSymptoms: noEvacuation,
      extremeHeadacheSymptoms: headache,
      anxietySymptoms: anxiety,
      nourishSigns: selectedNourishSigns.join(","),
      previousSymptoms: additionalConcernsController.text.toString(),
    );

    print("croppedImage: $croppedImage");

    final result = await ProgramService(repository: repository)
        .submitMealPlanTrackerService(model, croppedImage!);

    print("result: $result");

    if (result.runtimeType == GetProceedModel) {
      setstate(() {
        showProgress = false;
      });
      ("1" == widget.phases)
          ? Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen(index: 0)
            // MealPlanScreen()
          ),
              (route) => route.isFirst)
          : ("2" == widget.phases)
          ? Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (_) =>
              const CombinedPrepMealTransScreen(stage: 1)
            // MealPlanScreen()
          ),
              (route) => route.isFirst)
          : ("3" == widget.phases)
          ? Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (_) =>
              const CombinedPrepMealTransScreen(stage: 2)
            // MealPlanScreen()
          ),
              (route) => route.isFirst)
          : Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) =>
              const CombinedPrepMealTransScreen(stage: 3)
            // NewTransitionDesign(
            // totalDays: '', dayNumber: '', trackerVideoLink: trackerUrl),
          ),
              (route) => route.isFirst);
    } else {
      setstate(() {
        showProgress = false;
      });
      ErrorModel model = result as ErrorModel;
      AppConfig().showSnackbar(context, model.message ?? '', isError: true);
    }
  }

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  final ChiefQuestionRepo chefRepository = ChiefQuestionRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
